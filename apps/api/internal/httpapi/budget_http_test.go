package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"
)

func TestCurrentBudgetHTTP_RequiresAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/budget/current", "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, registerUser(t, e, "fresh@mail.com").call(e, http.MethodGet, "/budget/current", ""), http.StatusForbidden, "ONBOARDING_REQUIRED")
}

func TestCurrentBudgetHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com") // DAILY income
	acc := fundedWallet(t, e, u, 100_000)

	w := u.call(e, http.MethodGet, "/budget/current", "")
	if w.Code != http.StatusOK {
		t.Fatalf("current: %d %s", w.Code, w.Body)
	}
	if list, ok := decode(t, w)["envelopes"].([]any); !ok || len(list) != 0 {
		t.Fatalf("want an empty envelopes list: %s", w.Body)
	}

	w = u.call(e, http.MethodPost, "/envelopes", `{"name":"Makan","kind":"NEEDS","budgetPeriod":"DAILY","budgetLimitMinor":50000}`)
	id := decode(t, w)["id"].(string)
	postJournal(t, e, u, "/journals/expense", fmt.Sprintf(`{"accountId":%q,"envelopeId":%q,"amountMinor":20000,"occurredAt":%q}`,
		acc, id, e.now.UTC().Format(time.RFC3339)))

	got := decode(t, u.call(e, http.MethodGet, "/budget/current", ""))
	today := e.now.In(time.FixedZone("WIB", 7*3600)).Format("2006-01-02")
	period := got["period"].(map[string]any)
	if period["start"] != today || period["end"] != today || period["frequency"] != "DAILY" {
		t.Errorf("period = %v", period)
	}
	// One day left: the pool is Free Funds only, since the Makan cell is below zero.
	if got["currency"] != "IDR" || got["freeFundsTotalMinor"] != float64(100_000) || got["safeToSpendPerDayMinor"] != float64(100_000) {
		t.Errorf("totals = %v", got)
	}
	projection := got["projection"].(map[string]any)
	if len(projection) != 3 || projection["expectedLeftMinor"] != float64(80_000) || projection["incomeDueMinor"] != float64(0) || projection["billsDueMinor"] != float64(0) {
		t.Errorf("projection = %v", projection)
	}
	item := got["envelopes"].([]any)[0].(map[string]any)
	window := item["window"].(map[string]any)
	if item["id"] != id || item["name"] != "Makan" || item["kind"] != "NEEDS" || window["period"] != "DAILY" || window["start"] != today {
		t.Errorf("envelope = %v", item)
	}
	if item["totalMinor"] != float64(-20_000) || item["limitMinor"] != float64(50_000) ||
		item["spentMinor"] != float64(20_000) || item["remainingMinor"] != float64(30_000) {
		t.Errorf("figures = %v", item)
	}
	cell := item["overspentCells"].([]any)[0].(map[string]any)
	if cell["accountId"] != acc || cell["balanceMinor"] != float64(-20_000) {
		t.Errorf("overspent cell = %v", cell)
	}
	if v, has := item["requiredPerPeriodMinor"]; !has || v != nil {
		t.Errorf("requiredPerPeriodMinor = %#v, want null", v)
	}
}

// BR-31 and BR-46 through the API: a bill due today comes out of the projection and of what is safe to spend.
func TestCurrentBudgetHTTP_CountsRecurringItems(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com") // DAILY income, so the period is today
	acc := fundedWallet(t, e, u, 100_000)
	today := e.now.In(time.FixedZone("WIB", 7*3600)).Format(time.DateOnly)
	createRecurring(t, e, u, fmt.Sprintf(`{"kind":"EXPENSE","name":"Listrik","amountMinor":30000,"accountId":%q,"cycle":"MONTHLY","anchorDate":%q}`, acc, today))
	createRecurring(t, e, u, fmt.Sprintf(`{"kind":"INCOME","name":"Gaji","amountMinor":7000,"accountId":%q,"cycle":"MONTHLY","anchorDate":%q}`, acc, today))

	got := decode(t, u.call(e, http.MethodGet, "/budget/current", ""))
	p := got["projection"].(map[string]any)
	if p["billsDueMinor"] != float64(30_000) || p["incomeDueMinor"] != float64(7_000) || p["expectedLeftMinor"] != float64(77_000) ||
		got["safeToSpendPerDayMinor"] != float64(70_000) {
		t.Errorf("projection = %v, safe = %v", p, got["safeToSpendPerDayMinor"])
	}
}
