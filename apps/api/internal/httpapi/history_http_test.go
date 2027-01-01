package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func TestListJournalsHTTP_RequiresAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/journals", "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, registerUser(t, e, "fresh@mail.com").call(e, http.MethodGet, "/journals", ""), http.StatusForbidden, "ONBOARDING_REQUIRED")
}

func TestListJournalsHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")

	empty := decode(t, u.call(e, http.MethodGet, "/journals", ""))
	if items, ok := empty["items"].([]any); !ok || len(items) != 0 {
		t.Errorf("items = %#v, want an empty list", empty["items"])
	}
	if next, has := empty["nextCursor"]; !has || next != nil {
		t.Errorf("nextCursor = %#v, want null", next)
	}

	acc := fundedWallet(t, e, u, 10_000)
	// occurredNow() drops the fraction and could land before the opening balance.
	at := time.Now().Add(time.Minute)
	spent := postJournal(t, e, u, "/journals/expense",
		fmt.Sprintf(`{"accountId":%q,"amountMinor":1000,"occurredAt":%q,"note":"Nasi padang"}`, acc, at.UTC().Format(time.RFC3339)))

	page := decode(t, u.call(e, http.MethodGet, "/journals?limit=1&accountId="+acc, ""))
	item := page["items"].([]any)[0].(map[string]any)
	posting := item["postings"].([]any)[0].(map[string]any)
	if item["id"] != spent || item["type"] != "EXPENSE" || item["note"] != "Nasi padang" || item["occurredAt"] == nil ||
		item["runningBalanceMinor"] != float64(9_000) || posting["amountMinor"] != float64(-1_000) {
		t.Errorf("item = %v", item)
	}
	for _, f := range []string{"reversedAt", "reversalOf", "originalAmountMinor", "originalCurrency"} {
		if v, has := item[f]; !has || v != nil {
			t.Errorf("%s = %#v, want null", f, v)
		}
	}
	cursor, _ := page["nextCursor"].(string)
	rest := decode(t, u.call(e, http.MethodGet, "/journals?limit=1&accountId="+acc+"&cursor="+cursor, ""))
	items := rest["items"].([]any)
	if len(items) != 1 || items[0].(map[string]any)["type"] != "OPENING_BALANCE" || items[0].(map[string]any)["runningBalanceMinor"] != float64(10_000) || rest["nextCursor"] != nil {
		t.Errorf("second page = %v", rest)
	}

	// every query parameter binds
	today := at.In(time.FixedZone("WIB", 7*3600)).Format("2006-01-02")
	all := fmt.Sprintf("/journals?accountId=%s&envelopeId=%s&type=EXPENSE&from=%s&to=%s&q=padang&limit=100", acc, freeFundsID(t, e, u), today, today)
	found := decode(t, u.call(e, http.MethodGet, all, ""))["items"].([]any)
	if len(found) != 1 || found[0].(map[string]any)["id"] != spent {
		t.Errorf("filtered = %v", found)
	}
	if v := decode(t, u.call(e, http.MethodGet, "/journals", ""))["items"].([]any)[0].(map[string]any)["runningBalanceMinor"]; v != nil {
		t.Errorf("running balance without accountId = %v", v)
	}
}

func TestListJournalsHTTP_Errors(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	foreign := fundedWallet(t, e, onboardedUser(t, e, "b@mail.com"), 0)

	wantProblem(t, u.call(e, http.MethodGet, "/journals?accountId="+foreign, ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodGet, "/journals?envelopeId="+uuid.NewString(), ""), http.StatusNotFound, "NOT_FOUND")
	for _, query := range []string{"accountId=x", "from=2026-13-01", "limit=x"} {
		wantProblem(t, u.call(e, http.MethodGet, "/journals?"+query, ""), http.StatusBadRequest, "VALIDATION_FAILED")
	}
	for field, query := range map[string]string{"limit": "limit=101", "cursor": "cursor=nope", "type": "type=GIFT"} {
		p := wantProblem(t, u.call(e, http.MethodGet, "/journals?"+query, ""), http.StatusBadRequest, "VALIDATION_FAILED")
		wantFieldError(t, p, field, "INVALID")
	}
}

func TestListJournalsHTTP_SpentOn(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	cats := catalogCategories(t, e, u)
	acc := fundedWallet(t, e, u, 100_000)
	food := postJournal(t, e, u, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, cats["food_drinks"]), 4_000))
	bare := postJournal(t, e, u, "/journals/expense", journalBody(acc, "", 1_000))
	fuel := postJournal(t, e, u, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, cats["transport.fuel"]), 2_000))

	for query, want := range map[string]string{
		// A whole category holds its parts; a part only itself (ADR-0073).
		"spentOn=transport":        fmt.Sprint([]string{fuel}),
		"spentOn=transport.fuel":   fmt.Sprint([]string{fuel}),
		"spentOn=transport.public": fmt.Sprint([]string{}),
		"spentOn=food_drinks":      fmt.Sprint([]string{food}),
		"spentOn=none":             fmt.Sprint([]string{bare}),
		"spentOn=food_drinks,none": fmt.Sprint([]string{bare, food}),
	} {
		items := decode(t, u.call(e, http.MethodGet, "/journals?"+query, ""))["items"].([]any)
		got := []string{}
		for _, it := range items {
			got = append(got, it.(map[string]any)["id"].(string))
		}
		if fmt.Sprint(got) != want {
			t.Errorf("%s = %v, want %s", query, got, want)
		}
	}

	// ADR-0048: the text matches nothing here, the category sent with it does.
	byName := decode(t, u.call(e, http.MethodGet, "/journals?q=minuman&qCategories=food_drinks,groceries", ""))["items"].([]any)
	if len(byName) != 1 || byName[0].(map[string]any)["id"] != food {
		t.Errorf("q with qCategories = %v", byName)
	}

	b := onboardedUser(t, e, "b@mail.com")
	wantProblem(t, b.call(e, http.MethodGet, "/journals?spentOn=none&accountId="+acc, ""), http.StatusNotFound, "NOT_FOUND")
	if items := decode(t, b.call(e, http.MethodGet, "/journals?spentOn=none", ""))["items"].([]any); len(items) != 0 {
		t.Errorf("another user sees %v", items)
	}
}
