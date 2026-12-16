package httpapi_test

import (
	"net/http"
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
