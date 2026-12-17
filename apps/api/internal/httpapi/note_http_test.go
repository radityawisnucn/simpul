package httpapi_test

import (
	"net/http"
	"strings"
	"testing"

	"github.com/google/uuid"
)

func TestPatchJournalHTTP_RequiresAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	path := "/journals/" + uuid.NewString()
	wantProblem(t, send(e.r, http.MethodPatch, "/api/v1"+path, `{"note":"x"}`, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, registerUser(t, e, "fresh@mail.com").call(e, http.MethodPatch, path, `{"note":"x"}`), http.StatusForbidden, "ONBOARDING_REQUIRED")
}

func TestPatchJournalHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, `,"note":"kopi"`, 4_000))
	path := "/journals/" + id

	// No Idempotency-Key; the answer is the journal detail.
	w := u.callWithKey(e, "", http.MethodPatch, path, `{"note":" susu "}`)
	if w.Code != http.StatusOK {
		t.Fatalf("patch: %d %s", w.Code, w.Body)
	}
	got := decode(t, w)
	if got["id"] != id || got["note"] != "susu" || got["createdAt"] == nil || len(got["postings"].([]any)) != 1 {
		t.Errorf("detail = %v", got)
	}

	// Without a note field nothing changes.
	for _, body := range []string{`{}`, `{"notes":"x"}`, `null`} {
		p := wantProblem(t, u.call(e, http.MethodPatch, path, body), http.StatusBadRequest, "VALIDATION_FAILED")
		wantFieldError(t, p, "note", "REQUIRED")
	}
	p := wantProblem(t, u.call(e, http.MethodPatch, path, `{"note":"`+strings.Repeat("a", 141)+`"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "note", "TOO_LONG")
	p = wantProblem(t, u.call(e, http.MethodPatch, path, `{"note":5}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "note", "INVALID")
	for _, body := range []string{"", "not json"} {
		wantProblem(t, u.call(e, http.MethodPatch, path, body), http.StatusBadRequest, "VALIDATION_FAILED")
	}
	wantProblem(t, other.call(e, http.MethodPatch, path, `{"note":"x"}`), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPatch, "/journals/"+uuid.NewString(), `{"note":"x"}`), http.StatusNotFound, "NOT_FOUND")
	if v := getJournal(t, e, u, id)["note"]; v != "susu" {
		t.Errorf("note after refused patches = %v", v)
	}

	for _, body := range []string{`{"note":null}`, `{"note":""}`} {
		u.call(e, http.MethodPatch, path, `{"note":"isi"}`)
		w := u.call(e, http.MethodPatch, path, body)
		if w.Code != http.StatusOK {
			t.Fatalf("%s: %d %s", body, w.Code, w.Body)
		}
		if v, has := decode(t, w)["note"]; !has || v != nil {
			t.Errorf("%s: note = %#v, want null", body, v)
		}
		if v := getJournal(t, e, u, id)["note"]; v != nil {
			t.Errorf("%s: stored note = %#v", body, v)
		}
	}
}
