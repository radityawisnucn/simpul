package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func dayFromNow(n int) string { return time.Now().UTC().AddDate(0, 0, n).Format(time.DateOnly) }

func recurringBody(account, extra string) string {
	return fmt.Sprintf(`{"kind":"EXPENSE","name":"Netflix","amountMinor":54000,"accountId":%q,"cycle":"MONTHLY","anchorDate":%q%s}`, account, dayFromNow(5), extra)
}

func createRecurring(t *testing.T, e *authEnv, u acctUser, body string) map[string]any {
	t.Helper()
	w := u.call(e, http.MethodPost, "/recurring-items", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("create recurring item: %d %s", w.Code, w.Body)
	}
	return decode(t, w)
}

func TestRecurringHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	id := uuid.NewString()
	for _, c := range []struct{ method, path string }{
		{http.MethodGet, "/recurring-items"}, {http.MethodPost, "/recurring-items"}, {http.MethodPatch, "/recurring-items/" + id},
		{http.MethodDelete, "/recurring-items/" + id}, {http.MethodPost, "/recurring-items/" + id + "/settle"},
	} {
		wantProblem(t, send(e.r, c.method, "/api/v1"+c.path, "{}", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		wantProblem(t, registerUser(t, e, uuid.NewString()+"@mail.com").call(e, c.method, c.path, "{}"), http.StatusForbidden, "ONBOARDING_REQUIRED")
	}
	u := onboardedUser(t, e, "a@mail.com")
	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/recurring-items/"+id+"/settle", ""), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
}

func TestRecurringHTTP_CreateListUpdateDelete(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 1_000_000)

	it := createRecurring(t, e, u, recurringBody(acc, ""))
	if it["currency"] != "IDR" || it["isActive"] != true || it["nextDueDate"] != dayFromNow(5) || it["monthlyEquivalentMinor"] != float64(54000) ||
		it["envelopeId"] != nil || it["lastSettledAt"] != nil || it["categoryId"] != nil {
		t.Fatalf("item = %v", it)
	}
	id := it["id"].(string)
	createRecurring(t, e, u, fmt.Sprintf(`{"kind":"INCOME","name":"Gaji","amountMinor":9000000,"accountId":%q,"cycle":"MONTHLY","anchorDate":%q}`, acc, dayFromNow(9)))

	l := decode(t, u.call(e, http.MethodGet, "/recurring-items", ""))
	if l["currency"] != "IDR" || l["monthlyTotalMinor"] != float64(54000) || l["monthlyTotalExcludesForeign"] != false || len(l["items"].([]any)) != 2 {
		t.Errorf("list = %v", l)
	}
	if got := decode(t, other.call(e, http.MethodGet, "/recurring-items", "")); len(got["items"].([]any)) != 0 {
		t.Errorf("another user sees %v", got)
	}

	// Pause keeps the date, null clears, a validation error lists every field.
	w := u.call(e, http.MethodPatch, "/recurring-items/"+id, `{"isActive":false,"note":"x","categoryId":null}`)
	p := decode(t, w)
	if w.Code != http.StatusOK || p["isActive"] != false || p["daysUntilDue"] != nil || p["note"] != "x" || p["nextDueDate"] != dayFromNow(5) {
		t.Fatalf("pause: %d %v", w.Code, p)
	}
	w = u.call(e, http.MethodPatch, "/recurring-items/"+id, `{"note":null,"isActive":true}`)
	if p = decode(t, w); w.Code != http.StatusOK || p["note"] != nil || p["isActive"] != true {
		t.Fatalf("resume: %d %v", w.Code, p)
	}
	prob := wantProblem(t, u.call(e, http.MethodPatch, "/recurring-items/"+id, `{"name":" ","amountMinor":0}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, prob, "name", "REQUIRED")
	wantFieldError(t, prob, "amountMinor", "INVALID")
	wantProblem(t, u.call(e, http.MethodPatch, "/recurring-items/"+id, `{"envelopeId":"nope"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantProblem(t, other.call(e, http.MethodPatch, "/recurring-items/"+id, `{"name":"x"}`), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, other.call(e, http.MethodDelete, "/recurring-items/"+id, ""), http.StatusNotFound, "NOT_FOUND")

	if w := u.call(e, http.MethodDelete, "/recurring-items/"+id, ""); w.Code != http.StatusNoContent {
		t.Fatalf("delete: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodDelete, "/recurring-items/"+id, ""), http.StatusNotFound, "NOT_FOUND")
}

func TestRecurringHTTP_CreateErrors(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 1000)
	theirs := fundedWallet(t, e, other, 1000)
	food := newBudget(t, e, u, "Makan")
	tracking := createWallet(t, e, u, `{"name":"Bybit","type":"EWALLET","institutionName":"Bybit","currency":"USD","isBudgeted":false}`)["id"].(string)

	p := wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", fmt.Sprintf(`{"kind":"X","name":"","amountMinor":0,"accountId":%q,"cycle":"DAILY","anchorDate":"2020-01-01"}`, acc)), http.StatusBadRequest, "VALIDATION_FAILED")
	for field, code := range map[string]string{"kind": "INVALID", "name": "REQUIRED", "amountMinor": "INVALID", "cycle": "INVALID", "anchorDate": "INVALID"} {
		wantFieldError(t, p, field, code)
	}
	p = wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", fmt.Sprintf(`{"kind":"INCOME","name":"Gaji","amountMinor":5,"accountId":%q,"envelopeId":%q,"cycle":"WEEKLY","anchorDate":%q}`, acc, food, dayFromNow(1))), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "envelopeId", "NOT_ALLOWED")
	wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", recurringBody(tracking, fmt.Sprintf(`,"envelopeId":%q`, food))), http.StatusBadRequest, "ENVELOPE_NOT_ALLOWED")
	wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", recurringBody(theirs, "")), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", recurringBody(acc, fmt.Sprintf(`,"envelopeId":%q`, uuid.NewString()))), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, "/recurring-items", "not json"), http.StatusBadRequest, "VALIDATION_FAILED")

	// A USD tracking account: listed with a null equivalent, left out of the total and flagged.
	createRecurring(t, e, u, recurringBody(tracking, ""))
	createRecurring(t, e, u, recurringBody(acc, ""))
	l := decode(t, u.call(e, http.MethodGet, "/recurring-items", ""))
	if l["monthlyTotalMinor"] != float64(54000) || l["monthlyTotalExcludesForeign"] != true {
		t.Errorf("list = %v", l)
	}
}

func TestRecurringHTTP_Settle(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 100_000)
	it := createRecurring(t, e, u, recurringBody(acc, ""))
	id := it["id"].(string)
	path := "/recurring-items/" + id + "/settle"

	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, path, "")
	if w.Code != http.StatusCreated {
		t.Fatalf("settle: %d %s", w.Code, w.Body)
	}
	d := decode(t, w)
	if d["type"] != "EXPENSE" || d["recurringItemId"] != id || d["note"] != "Netflix" || d["postings"].([]any)[0].(map[string]any)["amountMinor"] != float64(-54000) {
		t.Fatalf("journal = %v", d)
	}
	if again := u.callWithKey(e, key, http.MethodPost, path, ""); again.Code != http.StatusCreated || decode(t, again)["id"] != d["id"] {
		t.Errorf("replay: %d %s", again.Code, again.Body)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, path, `{"amountMinor":1}`), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	if got := getJournal(t, e, u, d["id"].(string)); got["recurringItemId"] != id {
		t.Errorf("GET journal = %v", got)
	}
	l := decode(t, u.call(e, http.MethodGet, "/recurring-items", ""))
	moved := l["items"].([]any)[0].(map[string]any)
	if moved["nextDueDate"] == it["nextDueDate"] || moved["lastSettledAt"] == nil {
		t.Errorf("item after settle = %v", moved)
	}

	// 100,000 - 54,000 = 46,000 left: an edited amount above it is refused and the item stays.
	before := moved["nextDueDate"]
	wantProblem(t, u.call(e, http.MethodPost, path, `{"amountMinor":46001}`), http.StatusConflict, "INSUFFICIENT_FUNDS")
	p := wantProblem(t, u.call(e, http.MethodPost, path, `{"amountMinor":0}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "amountMinor", "INVALID")
	if w := u.call(e, http.MethodPost, path, fmt.Sprintf(`{"amountMinor":46000,"occurredAt":%q}`, occurredNow())); w.Code != http.StatusCreated {
		t.Fatalf("edited amount: %d %s", w.Code, w.Body)
	}
	if after := decode(t, u.call(e, http.MethodGet, "/recurring-items", ""))["items"].([]any)[0].(map[string]any); after["nextDueDate"] == before {
		t.Errorf("due date did not move on the second settle: %v", after)
	}

	wantProblem(t, other.call(e, http.MethodPost, path, ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, "/recurring-items/"+uuid.NewString()+"/settle", ""), http.StatusNotFound, "NOT_FOUND")
	u.call(e, http.MethodPatch, "/recurring-items/"+id, `{"isActive":false}`)
	wantProblem(t, u.call(e, http.MethodPost, path, ""), http.StatusConflict, "RECURRING_PAUSED")

	// Deleting the item leaves its journals without a link.
	if w := u.call(e, http.MethodDelete, "/recurring-items/"+id, ""); w.Code != http.StatusNoContent {
		t.Fatalf("delete: %d %s", w.Code, w.Body)
	}
	if got := getJournal(t, e, u, d["id"].(string)); got["recurringItemId"] != nil {
		t.Errorf("journal after delete = %v", got)
	}
}
