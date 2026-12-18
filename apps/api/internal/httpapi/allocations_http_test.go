package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"

	"github.com/google/uuid"
)

func allocBody(account string, lines ...string) string {
	body := fmt.Sprintf(`{"accountId":%q,"occurredAt":%q,"lines":[`, account, occurredNow())
	for i, l := range lines {
		if i > 0 {
			body += ","
		}
		body += l
	}
	return body + "]}"
}

func allocLine(envelope string, amount int64) string {
	return fmt.Sprintf(`{"envelopeId":%q,"amountMinor":%d}`, envelope, amount)
}

func freeFundsOf(t *testing.T, e *authEnv, u acctUser) string {
	t.Helper()
	w := u.call(e, http.MethodGet, "/envelopes", "")
	return decode(t, w)["items"].([]any)[0].(map[string]any)["id"].(string)
}

func TestAllocationsHTTP_RequireAuthOnboardingAndKey(t *testing.T) {
	e := newAuthEnv(t, true)
	body := allocBody(uuid.NewString(), allocLine(uuid.NewString(), 1))
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/allocations", body, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, registerUser(t, e, "fresh@mail.com").call(e, http.MethodPost, "/allocations", body), http.StatusForbidden, "ONBOARDING_REQUIRED")
	u := onboardedUser(t, e, "a@mail.com")
	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/allocations", body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
}

func TestAllocationsHTTP_Create(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 1_000_000)
	food, savings, ff := newBudget(t, e, u, "Makan"), newBudget(t, e, u, "Dana Darurat"), freeFundsOf(t, e, u)
	// The opening balance of a Wallet lands in Free Funds.
	key := uuid.NewString()
	body := allocBody(acc, allocLine(food, 300_000), allocLine(savings, 200_000))

	w := u.callWithKey(e, key, http.MethodPost, "/allocations", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	d := decode(t, w)
	postings := d["postings"].([]any)
	if d["type"] != "ALLOCATION" || d["id"] == nil || d["createdAt"] == nil || len(postings) != 3 {
		t.Fatalf("detail = %v", d)
	}
	sum := map[string]float64{}
	for _, p := range postings {
		m := p.(map[string]any)
		sum[m["envelopeId"].(string)] = m["amountMinor"].(float64)
	}
	if sum[ff] != -500_000 || sum[food] != 300_000 || sum[savings] != 200_000 {
		t.Errorf("postings = %v", sum)
	}

	// The same key and body replay the 201; the same key with another body is 422.
	again := u.callWithKey(e, key, http.MethodPost, "/allocations", body)
	if again.Code != http.StatusCreated || decode(t, again)["id"] != d["id"] {
		t.Errorf("replay: %d %s", again.Code, again.Body)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/allocations", allocBody(acc, allocLine(food, 1))), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	if got := getJournal(t, e, u, d["id"].(string)); got["type"] != "ALLOCATION" {
		t.Errorf("GET = %v", got)
	}

	// occurredAt is optional.
	w = u.call(e, http.MethodPost, "/allocations", fmt.Sprintf(`{"accountId":%q,"lines":[%s]}`, acc, allocLine(food, 1)))
	if w.Code != http.StatusCreated {
		t.Errorf("without occurredAt: %d %s", w.Code, w.Body)
	}

	// Errors: Free Funds left is 499,999; nothing else is written.
	wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(acc, allocLine(food, 500_000))), http.StatusConflict, "INSUFFICIENT_FUNDS")
	wantProblem(t, other.call(e, http.MethodPost, "/allocations", allocBody(acc, allocLine(food, 1))), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(acc, allocLine(uuid.NewString(), 1))), http.StatusNotFound, "NOT_FOUND")
	p := wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(acc, allocLine(food, 1), allocLine(food, 2), allocLine(ff, 3), allocLine(savings, 0))), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "lines[1].envelopeId", "DUPLICATE")
	wantFieldError(t, p, "lines[3].amountMinor", "INVALID")
	p = wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(acc, allocLine(ff, 3))), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "lines[0].envelopeId", "NOT_ALLOWED")
	p = wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(acc)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "lines", "INVALID")
	for _, bad := range []string{`{}`, `{"accountId":"x"}`, "not json"} {
		wantProblem(t, u.call(e, http.MethodPost, "/allocations", bad), http.StatusBadRequest, "VALIDATION_FAILED")
	}

	// A tracking account has no Free Funds cell; a Wallet with Pockets takes no allocation itself.
	tracking := createWallet(t, e, u, `{"name":"Bybit","type":"EWALLET","institutionName":"Bybit","currency":"USD","isBudgeted":false}`)["id"].(string)
	wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(tracking, allocLine(food, 1))), http.StatusBadRequest, "ENVELOPE_NOT_ALLOWED")
	wallet := fundedWallet(t, e, u, 0)
	if w := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Saku","parentAccountId":%q}`, wallet)); w.Code != http.StatusCreated {
		t.Fatalf("pocket: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/allocations", allocBody(wallet, allocLine(food, 1))), http.StatusConflict, "ACCOUNT_HAS_POCKETS")
}

func TestAllocationsHTTP_AmendAndVoid(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 1_000)
	food, savings := newBudget(t, e, u, "Makan"), newBudget(t, e, u, "Dana Darurat")
	id := postAllocation(t, e, u, allocBody(acc, allocLine(food, 900)))

	w := u.call(e, http.MethodPost, "/journals/"+id+"/amend", fmt.Sprintf(`{"accountId":%q,"occurredAt":%q,"lines":[%s,%s]}`,
		acc, occurredNow(), allocLine(food, 400), allocLine(savings, 600)))
	if w.Code != http.StatusCreated {
		t.Fatalf("amend: %d %s", w.Code, w.Body)
	}
	if j := decode(t, w)["journal"].(map[string]any); j["type"] != "ALLOCATION" || len(j["postings"].([]any)) != 3 {
		t.Errorf("amended = %v", j)
	}
	// Above Free Funds on the net, and not an allocation body.
	amended := getJournal(t, e, u, id)["amendedBy"].(string)
	wantProblem(t, u.call(e, http.MethodPost, "/journals/"+amended+"/amend", fmt.Sprintf(`{"accountId":%q,"occurredAt":%q,"lines":[%s]}`,
		acc, occurredNow(), allocLine(food, 1_001))), http.StatusConflict, "INSUFFICIENT_FUNDS")
	p := wantProblem(t, u.call(e, http.MethodPost, "/journals/"+amended+"/amend", journalBody(acc, "", 5)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "lines", "INVALID")
	if w := u.call(e, http.MethodPost, "/journals/"+amended+"/reverse", ""); w.Code != http.StatusCreated {
		t.Errorf("void: %d %s", w.Code, w.Body)
	}
}

func postAllocation(t *testing.T, e *authEnv, u acctUser, body string) string {
	t.Helper()
	return postJournalDetail(t, e, u, "/allocations", body)
}

// postJournalDetail is postJournal for the endpoints that answer a journal detail.
func postJournalDetail(t *testing.T, e *authEnv, u acctUser, path, body string) string {
	t.Helper()
	w := u.call(e, http.MethodPost, path, body)
	if w.Code != http.StatusCreated {
		t.Fatalf("%s: %d %s", path, w.Code, w.Body)
	}
	return decode(t, w)["id"].(string)
}

func TestAllocationsLastHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 1_000_000)
	food, savings := newBudget(t, e, u, "Makan"), newBudget(t, e, u, "Dana Darurat")
	path := "/allocations/last?accountId=" + acc

	wantProblem(t, send(e.r, http.MethodGet, "/api/v1"+path, "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	// No allocation yet is an empty list, not 404.
	w := u.call(e, http.MethodGet, path, "")
	got := decode(t, w)
	if lines, ok := got["lines"].([]any); w.Code != http.StatusOK || !ok || len(lines) != 0 || got["journalId"] != nil {
		t.Fatalf("empty: %d %s", w.Code, w.Body)
	}

	id := postAllocation(t, e, u, allocBody(acc, allocLine(food, 100_000), allocLine(savings, 50_000)))
	got = decode(t, u.call(e, http.MethodGet, path, ""))
	lines := got["lines"].([]any)
	if got["journalId"] != id || got["occurredAt"] == nil || len(lines) != 2 ||
		lines[0].(map[string]any)["envelopeId"] != food || lines[0].(map[string]any)["amountMinor"] != float64(100_000) {
		t.Errorf("last = %v", got)
	}
	// A voided allocation is skipped.
	u.call(e, http.MethodPost, "/journals/"+id+"/reverse", "")
	if got := decode(t, u.call(e, http.MethodGet, path, "")); len(got["lines"].([]any)) != 0 {
		t.Errorf("after void: %v", got)
	}

	wantProblem(t, other.call(e, http.MethodGet, path, ""), http.StatusNotFound, "NOT_FOUND")
	for _, bad := range []string{"/allocations/last", "/allocations/last?accountId=x"} {
		wantProblem(t, u.call(e, http.MethodGet, bad, ""), http.StatusBadRequest, "VALIDATION_FAILED")
	}
}

func TestAllocationsShortfallsHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 1_000_000)
	w := u.call(e, http.MethodPost, "/envelopes", `{"name":"Sewa","kind":"NEEDS","budgetPeriod":"MONTHLY","budgetLimitMinor":700000}`)
	if w.Code != http.StatusCreated {
		t.Fatal(w.Body)
	}
	rent := decode(t, w)["id"].(string)
	newBudget(t, e, u, "Bebas") // no limit: not listed
	postAllocation(t, e, u, allocBody(acc, allocLine(rent, 200_000)))

	path := "/allocations/shortfalls?accountId=" + acc
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1"+path, "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	w = u.call(e, http.MethodGet, path, "")
	items, ok := decode(t, w)["items"].([]any)
	if w.Code != http.StatusOK || !ok || len(items) != 1 {
		t.Fatalf("shortfalls: %d %s", w.Code, w.Body)
	}
	if it := items[0].(map[string]any); it["envelopeId"] != rent || it["suggestedMinor"] != float64(500_000) || it["basis"] != "LIMIT" {
		t.Errorf("item = %v", it)
	}
	wantProblem(t, other.call(e, http.MethodGet, path, ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodGet, "/allocations/shortfalls", ""), http.StatusBadRequest, "VALIDATION_FAILED")
}
