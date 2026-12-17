package httpapi_test

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/google/uuid"
)

// postJournal creates a journal and returns its id.
func postJournal(t *testing.T, e *authEnv, u acctUser, path, body string) string {
	t.Helper()
	w := u.call(e, http.MethodPost, path, body)
	if w.Code != http.StatusCreated {
		t.Fatalf("%s: %d %s", path, w.Code, w.Body)
	}
	return decode(t, w)["journal"].(map[string]any)["id"].(string)
}

func getJournal(t *testing.T, e *authEnv, u acctUser, id string) map[string]any {
	t.Helper()
	w := u.call(e, http.MethodGet, "/journals/"+id, "")
	if w.Code != http.StatusOK {
		t.Fatalf("get journal: %d %s", w.Code, w.Body)
	}
	return decode(t, w)
}

func TestJournalDetailHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, `,"note":"kopi"`, 4_000))

	got := getJournal(t, e, u, id)
	if got["id"] != id || got["type"] != "EXPENSE" || got["note"] != "kopi" || got["createdAt"] == "" {
		t.Errorf("detail = %v", got)
	}
	if p := got["postings"].([]any); len(p) != 1 || p[0].(map[string]any)["amountMinor"] != float64(-4_000) {
		t.Errorf("postings = %v", got["postings"])
	}
	for _, field := range []string{"reversedAt", "reversalOf", "reversedBy", "amendsId", "amendedBy"} {
		if v, ok := got[field]; !ok || v != nil {
			t.Errorf("%s = %v, want null", field, v)
		}
	}
	wantProblem(t, other.call(e, http.MethodGet, "/journals/"+id, ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodGet, "/journals/"+uuid.NewString(), ""), http.StatusNotFound, "NOT_FOUND")
}

func TestReverseHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, "", 4_000))
	second := postJournal(t, e, u, "/journals/expense", journalBody(acc, "", 1_000))
	path := "/journals/" + id + "/reverse"

	wantProblem(t, u.callWithKey(e, "", http.MethodPost, path, ""), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	wantProblem(t, other.call(e, http.MethodPost, path, ""), http.StatusNotFound, "NOT_FOUND")

	key := uuid.NewString()
	first := u.callWithKey(e, key, http.MethodPost, path, "")
	if first.Code != http.StatusCreated {
		t.Fatalf("reverse: %d %s", first.Code, first.Body)
	}
	got := decode(t, first)
	if got["journal"].(map[string]any)["type"] != "REVERSAL" {
		t.Errorf("journal = %v", got["journal"])
	}
	accounts := got["balances"].(map[string]any)["accounts"].([]any)
	if len(accounts) != 1 || accounts[0].(map[string]any)["balanceMinor"] != float64(9_000) {
		t.Errorf("accounts = %v", accounts)
	}
	if again := u.callWithKey(e, key, http.MethodPost, path, ""); again.Code != http.StatusCreated || again.Body.String() != first.Body.String() {
		t.Errorf("replay: %d %s", again.Code, again.Body)
	}
	// The hash covers the journal id, so a key cannot be replayed on another journal.
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/journals/"+second+"/reverse", ""), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	wantProblem(t, u.call(e, http.MethodPost, path, ""), http.StatusConflict, "ALREADY_REVERSED")
	mirror := got["journal"].(map[string]any)["id"].(string)
	wantProblem(t, u.call(e, http.MethodPost, "/journals/"+mirror+"/reverse", ""), http.StatusConflict, "NOT_REVERSIBLE")
}

func TestAmendHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, "", 4_000))
	path, body := "/journals/"+id+"/amend", journalBody(acc, `,"note":"makan"`, 6_000)

	wantProblem(t, u.callWithKey(e, "", http.MethodPost, path, body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	wantProblem(t, other.call(e, http.MethodPost, path, body), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, path, journalBody(acc, `,"toAccountId":"`+acc+`"`, 6_000)), http.StatusBadRequest, "VALIDATION_FAILED")

	key := uuid.NewString()
	first := u.callWithKey(e, key, http.MethodPost, path, body)
	if first.Code != http.StatusCreated {
		t.Fatalf("amend: %d %s", first.Code, first.Body)
	}
	got := decode(t, first)
	journal := got["journal"].(map[string]any)
	accounts := got["balances"].(map[string]any)["accounts"].([]any)
	if journal["type"] != "EXPENSE" || journal["note"] != "makan" || accounts[0].(map[string]any)["balanceMinor"] != float64(4_000) {
		t.Errorf("result = %v", got)
	}
	if again := u.callWithKey(e, key, http.MethodPost, path, body); again.Code != http.StatusCreated || again.Body.String() != first.Body.String() {
		t.Errorf("replay: %d %s", again.Code, again.Body)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, path, journalBody(acc, "", 7_000)), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	wantProblem(t, u.call(e, http.MethodPost, path, body), http.StatusConflict, "ALREADY_REVERSED")
	if v := getJournal(t, e, u, id)["amendedBy"]; v != journal["id"] {
		t.Errorf("amendedBy = %v, want %v", v, journal["id"])
	}
}

func TestAdjustHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 100_000)
	path, body := "/accounts/"+acc+"/adjust", `{"balanceMinor":34500}`

	wantProblem(t, u.callWithKey(e, "", http.MethodPost, path, body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	wantProblem(t, other.call(e, http.MethodPost, path, body), http.StatusNotFound, "NOT_FOUND")

	key := uuid.NewString()
	first := u.callWithKey(e, key, http.MethodPost, path, body)
	if first.Code != http.StatusCreated {
		t.Fatalf("adjust: %d %s", first.Code, first.Body)
	}
	got := decode(t, first)
	journal := got["journal"].(map[string]any)
	if journal["type"] != "ADJUSTMENT" || journal["postings"].([]any)[0].(map[string]any)["amountMinor"] != float64(-65_500) {
		t.Errorf("journal = %v", journal)
	}
	if again := u.callWithKey(e, key, http.MethodPost, path, body); again.Code != http.StatusCreated || again.Body.String() != first.Body.String() {
		t.Errorf("replay: %d %s", again.Code, again.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, path, body), http.StatusBadRequest, "VALIDATION_FAILED")
}

func TestAdjustRequiresBalanceHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 100_000)
	path := "/accounts/" + acc + "/adjust"

	for _, body := range []string{`{}`, `{"balance":5000}`, `{"balanceMinor":null}`} {
		w := u.call(e, http.MethodPost, path, body)
		wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
		if s := w.Body.String(); !strings.Contains(s, `"field":"balanceMinor"`) || !strings.Contains(s, `"code":"REQUIRED"`) {
			t.Errorf("%s: %s", body, s)
		}
	}
	// An explicit 0 is a real balance. The difference proves the rejected calls wrote nothing.
	w := u.call(e, http.MethodPost, path, `{"balanceMinor":0}`)
	if w.Code != http.StatusCreated {
		t.Fatalf("adjust to 0: %d %s", w.Code, w.Body)
	}
	if p := decode(t, w)["journal"].(map[string]any)["postings"].([]any); p[0].(map[string]any)["amountMinor"] != float64(-100_000) {
		t.Errorf("postings = %v", p)
	}
}

// A missing journal is named as such; a missing account or Budget keeps its own message.
func TestNotFoundDetailHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, "", 4_000))
	missing := uuid.NewString()
	wantDetail := func(w *httptest.ResponseRecorder, want string) {
		t.Helper()
		if got := wantProblem(t, w, http.StatusNotFound, "NOT_FOUND")["detail"]; got != want {
			t.Errorf("detail = %v, want %q", got, want)
		}
	}

	for _, c := range []struct {
		u  acctUser
		id string
	}{{other, id}, {u, missing}} {
		wantDetail(c.u.call(e, http.MethodGet, "/journals/"+c.id, ""), "journal not found")
		wantDetail(c.u.call(e, http.MethodPatch, "/journals/"+c.id, `{"note":"x"}`), "journal not found")
		wantDetail(c.u.call(e, http.MethodPost, "/journals/"+c.id+"/reverse", ""), "journal not found")
		wantDetail(c.u.call(e, http.MethodPost, "/journals/"+c.id+"/amend", journalBody(acc, "", 1_000)), "journal not found")
	}
	const ledgerDetail = "account or envelope not found"
	wantDetail(u.call(e, http.MethodPost, "/journals/expense", journalBody(missing, "", 1_000)), ledgerDetail)
	wantDetail(u.call(e, http.MethodPost, "/journals/"+id+"/amend", journalBody(missing, "", 1_000)), ledgerDetail)
	wantDetail(u.call(e, http.MethodPost, "/accounts/"+missing+"/adjust", `{"balanceMinor":1}`), ledgerDetail)
}
