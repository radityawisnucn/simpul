package httpapi_test

import (
	"context"
	"fmt"
	"net/http"
	"testing"
	"time"
)

// midday puts the user in the fixed-offset zone where it is about noon now, so a DAILY period cannot change
// between the journal and the request, whatever time the test runs.
func midday(t *testing.T, e *authEnv, u acctUser) {
	t.Helper()
	offset := time.Now().UTC().Hour() - 12 // local = UTC - offset; Etc/GMT+N is N hours behind UTC
	zone := "Etc/GMT"
	if offset > 0 {
		zone += fmt.Sprintf("+%d", offset)
	} else if offset < 0 {
		zone += fmt.Sprintf("-%d", -offset)
	}
	if _, err := e.pool.Exec(context.Background(), `UPDATE users SET timezone = $2 WHERE id = $1`, u.id, zone); err != nil {
		t.Fatal(err)
	}
}

func TestReportsHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	for _, path := range []string{"/reports/summary", "/reports/cashflow?from=2026-12-01&to=2026-12-02&granularity=day", "/reports/ratio", "/reports/categories?from=2026-12-01&to=2026-12-02", "/reports/streak?from=2026-12-01&to=2026-12-02"} {
		wantProblem(t, send(e.r, http.MethodGet, "/api/v1"+path, "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		wantProblem(t, registerUser(t, e, "fresh"+fmt.Sprint(len(path))+"@mail.com").call(e, http.MethodGet, path, ""), http.StatusForbidden, "ONBOARDING_REQUIRED")
	}
}

func TestReportsHTTP_Summary(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	midday(t, e, u)
	acc := fundedWallet(t, e, u, 50_000)
	otherAcc := fundedWallet(t, e, other, 9_000_000)
	postJournal(t, e, other, "/journals/income", fmt.Sprintf(`{"accountId":%q,"amountMinor":4000,"occurredAt":%q}`, otherAcc, time.Now().UTC().Format(time.RFC3339)))
	postJournal(t, e, u, "/journals/income", fmt.Sprintf(`{"accountId":%q,"amountMinor":7000,"occurredAt":%q}`, acc, time.Now().UTC().Format(time.RFC3339)))

	s := decode(t, u.call(e, http.MethodGet, "/reports/summary", ""))
	// DAILY pay cycle: the period is today, in the user's timezone.
	period := s["period"].(map[string]any)
	if s["currency"] != "IDR" || s["netWorthMinor"] != float64(57_000) || s["periodInflowMinor"] != float64(7_000) || s["periodOutflowMinor"] != float64(0) ||
		s["freeFundsTotalMinor"] != float64(57_000) || s["approximated"] != false || s["foreignCurrencyExcluded"] != false || s["excludedJournalCount"] != float64(0) ||
		period["start"] != period["end"] {
		t.Errorf("summary = %v", s)
	}
	if got := decode(t, u.call(e, http.MethodGet, "/reports/summary?displayCurrency=IDR", "")); got["currency"] != "IDR" {
		t.Errorf("IDR: %v", got)
	}
	// No rate is stored, so the IDR journal cannot become dollars: it is left out and counted.
	if got := decode(t, u.call(e, http.MethodGet, "/reports/summary?displayCurrency=USD", "")); got["currency"] != "USD" || got["foreignCurrencyExcluded"] != true || got["excludedJournalCount"] != float64(1) {
		t.Errorf("USD: %v", got)
	}
	p := wantProblem(t, u.call(e, http.MethodGet, "/reports/summary?displayCurrency=EUR", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "displayCurrency", "UNSUPPORTED")

	// The other user's own figures, and nothing of ours in them.
	o := decode(t, other.call(e, http.MethodGet, "/reports/summary", ""))
	if o["netWorthMinor"] != float64(9_004_000) || o["periodInflowMinor"] != float64(4_000) {
		t.Errorf("other summary = %v", o)
	}
	today := time.Now().UTC().Format(time.DateOnly)
	oc := decode(t, other.call(e, http.MethodGet, "/reports/cashflow?from="+today+"&to="+today+"&granularity=day", ""))
	if len(oc["series"].([]any)) != 1 {
		t.Errorf("other cashflow = %v", oc)
	}
	if r := decode(t, other.call(e, http.MethodGet, "/reports/ratio", "")); r["unassignedMinor"] != float64(0) {
		t.Errorf("other ratio = %v", r)
	}
}

func TestReportsHTTP_Cashflow(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")

	cf := decode(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2026-12-01&to=2026-12-03&granularity=day", ""))
	series, ok := cf["series"].([]any)
	if !ok || len(series) != 3 || cf["granularity"] != "day" || cf["from"] != "2026-12-01" {
		t.Fatalf("cashflow = %v", cf)
	}
	if first := series[0].(map[string]any); first["start"] != "2026-12-01" || first["inflowMinor"] != float64(0) || first["netMinor"] != float64(0) {
		t.Errorf("first = %v", first)
	}
	if w := decode(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2026-12-02&to=2026-12-09&granularity=week", "")); len(w["series"].([]any)) != 2 {
		t.Errorf("weeks = %v", w)
	}

	p := wantProblem(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2026-12-05&to=2026-12-01&granularity=day", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "to", "BEFORE_FROM")
	p = wantProblem(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2024-01-01&to=2026-12-01&granularity=day", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "to", "RANGE_TOO_LONG")
	wantProblem(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2026-12-01&to=2026-12-02&granularity=hour", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	wantProblem(t, u.call(e, http.MethodGet, "/reports/cashflow?from=2026-12-01&to=2026-12-02", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	wantProblem(t, u.call(e, http.MethodGet, "/reports/cashflow?from=nope&to=2026-12-02&granularity=day", ""), http.StatusBadRequest, "VALIDATION_FAILED")
}

func TestReportsHTTP_Ratio(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	midday(t, e, u)
	acc := fundedWallet(t, e, u, 100_000)
	food := newBudget(t, e, u, "Makan")
	// The opening balance is no income; spending from a Budget needs money in its cell.
	postJournal(t, e, u, "/transfers/envelope", fmt.Sprintf(`{"accountId":%q,"fromEnvelopeId":%q,"toEnvelopeId":%q,"amountMinor":20000,"occurredAt":%q}`,
		acc, freeFundsID(t, e, u), food, time.Now().UTC().Format(time.RFC3339)))
	postJournal(t, e, u, "/journals/expense", fmt.Sprintf(`{"accountId":%q,"envelopeId":%q,"amountMinor":5000,"occurredAt":%q}`, acc, food, time.Now().UTC().Format(time.RFC3339)))
	postJournal(t, e, u, "/journals/expense", fmt.Sprintf(`{"accountId":%q,"amountMinor":3000,"occurredAt":%q}`, acc, time.Now().UTC().Format(time.RFC3339)))

	r := decode(t, u.call(e, http.MethodGet, "/reports/ratio", ""))
	kinds := r["kinds"].([]any)
	needs := kinds[0].(map[string]any)
	if len(kinds) != 3 || r["unassignedMinor"] != float64(3_000) || needs["kind"] != "NEEDS" || needs["spentMinor"] != float64(5_000) ||
		needs["shareTenths"] != float64(1000) || needs["targetPercent"] != float64(50) || kinds[2].(map[string]any)["kind"] != "SAVINGS" {
		t.Errorf("ratio = %v", r)
	}
}
