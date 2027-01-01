package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
)

// catalogCategories maps code to id from GET /onboarding/catalog.
func catalogCategories(t *testing.T, e *authEnv, u acctUser) map[string]string {
	t.Helper()
	w := u.call(e, http.MethodGet, "/onboarding/catalog", "")
	if w.Code != http.StatusOK {
		t.Fatalf("catalog: %d %s", w.Code, w.Body)
	}
	list, _ := decode(t, w)["categories"].([]any)
	out := map[string]string{}
	for _, c := range list {
		m := c.(map[string]any)
		if m["id"] == nil || m["type"] == nil || m["icon"] == nil {
			t.Fatalf("category = %v", m)
		}
		out[m["code"].(string)] = m["id"].(string)
	}
	return out
}

func TestCatalogHTTP_ListsCategories(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "fresh@mail.com") // setup is not finished yet
	cats := catalogCategories(t, e, u)
	if len(cats) != 89 || cats["food_drinks.coffee_snacks"] == "" || cats["food_drinks"] == "" || cats["salary"] == "" {
		t.Errorf("categories = %v", cats)
	}
}

func TestJournalCategoryHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	cats := catalogCategories(t, e, u)
	acc := fundedWallet(t, e, u, 100_000)
	food, transport, salary := cats["food_drinks"], cats["transport"], cats["salary"]

	// Create: the category is answered by the detail; a wrong type or unknown id is a field error.
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, food), 4_000))
	if got := getJournal(t, e, u, id)["categoryId"]; got != food {
		t.Errorf("expense categoryId = %v, want %s", got, food)
	}
	p := wantProblem(t, u.call(e, http.MethodPost, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, salary), 1_000)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "WRONG_TYPE")
	p = wantProblem(t, u.call(e, http.MethodPost, "/journals/income", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, food), 1_000)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "WRONG_TYPE")
	p = wantProblem(t, u.call(e, http.MethodPost, "/journals/income", journalBody(acc, `,"categoryId":"00000000-0000-4000-8000-000000000001"`, 1_000)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "UNKNOWN")
	inc := postJournal(t, e, u, "/journals/income", journalBody(acc, "", 1_000))
	if v, has := getJournal(t, e, u, inc)["categoryId"]; !has || v != nil {
		t.Errorf("income without category: %#v", v)
	}

	// PATCH: category alone, with the note, cleared with null; {} still asks for a note.
	path := "/journals/" + id
	w := u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"categoryId":%q}`, transport))
	if w.Code != http.StatusOK || decode(t, w)["categoryId"] != transport {
		t.Fatalf("patch category: %d %s", w.Code, w.Body)
	}
	w = u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"note":"kopi","categoryId":%q}`, food))
	if got := decode(t, w); w.Code != http.StatusOK || got["categoryId"] != food || got["note"] != "kopi" {
		t.Fatalf("patch both: %d %s", w.Code, w.Body)
	}
	p = wantProblem(t, u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"note":"x","categoryId":%q}`, salary)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "WRONG_TYPE")
	p = wantProblem(t, u.call(e, http.MethodPatch, path, `{"categoryId":"nope"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "INVALID")
	p = wantProblem(t, u.call(e, http.MethodPatch, path, `{}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "note", "REQUIRED")
	w = u.call(e, http.MethodPatch, path, `{"categoryId":null}`)
	if v, has := decode(t, w)["categoryId"]; w.Code != http.StatusOK || !has || v != nil {
		t.Fatalf("clear: %d %s", w.Code, w.Body)
	}
	if got := getJournal(t, e, u, id); got["note"] != "kopi" {
		t.Errorf("note after category-only patches = %v", got["note"])
	}

	// Amend keeps the category unless it is replaced; the reversal copies it.
	u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"categoryId":%q}`, food))
	w = u.call(e, http.MethodPost, path+"/amend", journalBody(acc, "", 5_000))
	if w.Code != http.StatusCreated {
		t.Fatalf("amend: %d %s", w.Code, w.Body)
	}
	amended := decode(t, w)["journal"].(map[string]any)["id"].(string)
	if got := getJournal(t, e, u, amended)["categoryId"]; got != food {
		t.Errorf("amended category = %v, want %s", got, food)
	}
	w = u.call(e, http.MethodPost, "/journals/"+amended+"/amend", journalBody(acc, fmt.Sprintf(`,"categoryId":%q`, transport), 5_000))
	if w.Code != http.StatusCreated || getJournal(t, e, u, decode(t, w)["journal"].(map[string]any)["id"].(string))["categoryId"] != transport {
		t.Errorf("amend with category: %d %s", w.Code, w.Body)
	}
	if got := getJournal(t, e, u, getJournal(t, e, u, id)["reversedBy"].(string))["categoryId"]; got != food {
		t.Errorf("reversal category = %v, want %s", got, food)
	}

	// The amended-away journal and its reversal keep their category; the note stays editable.
	wantProblem(t, u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"categoryId":%q}`, transport)), http.StatusConflict, "NOT_REVERSIBLE")
	reversal := getJournal(t, e, u, id)["reversedBy"].(string)
	p = wantProblem(t, u.call(e, http.MethodPatch, "/journals/"+reversal, `{"categoryId":null}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "categoryId", "NOT_ALLOWED")
	if w := u.call(e, http.MethodPatch, path, `{"note":"lama"}`); w.Code != http.StatusOK {
		t.Errorf("note of an amended journal: %d %s", w.Code, w.Body)
	}
}

func TestBudgetDefaultCategoryHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	cats := catalogCategories(t, e, u)
	acc := fundedWallet(t, e, u, 100_000)

	w := u.call(e, http.MethodPost, "/envelopes", fmt.Sprintf(`{"name":"Makan","kind":"NEEDS","defaultCategoryId":%q}`, cats["food_drinks"]))
	if w.Code != http.StatusCreated || decode(t, w)["defaultCategoryId"] != cats["food_drinks"] {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	p := wantProblem(t, u.call(e, http.MethodPost, "/envelopes", fmt.Sprintf(`{"name":"Gaji","kind":"NEEDS","defaultCategoryId":%q}`, cats["salary"])), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "defaultCategoryId", "WRONG_TYPE")

	// An expense on the Budget without a category takes its default.
	id := postJournal(t, e, u, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"envelopeId":%q`, b["id"]), 1_000))
	if got := getJournal(t, e, u, id)["categoryId"]; got != cats["food_drinks"] {
		t.Errorf("default category = %v", got)
	}

	path := "/envelopes/" + b["id"].(string)
	version := int(b["version"].(float64))
	w = u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"version":%d,"defaultCategoryId":%q}`, version, cats["transport"]))
	if w.Code != http.StatusOK || decode(t, w)["defaultCategoryId"] != cats["transport"] {
		t.Fatalf("update: %d %s", w.Code, w.Body)
	}
	w = u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"version":%d,"defaultCategoryId":null}`, version+1))
	if v, has := decode(t, w)["defaultCategoryId"]; w.Code != http.StatusOK || !has || v != nil {
		t.Fatalf("clear: %d %s", w.Code, w.Body)
	}
	p = wantProblem(t, u.call(e, http.MethodPatch, path, fmt.Sprintf(`{"version":%d,"defaultCategoryId":"nope"}`, version+2)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "defaultCategoryId", "INVALID")
}
