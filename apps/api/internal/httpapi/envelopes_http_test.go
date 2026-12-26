package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"
)

func items(t *testing.T, e *authEnv, u acctUser) []any {
	t.Helper()
	w := u.call(e, http.MethodGet, "/envelopes", "")
	if w.Code != http.StatusOK {
		t.Fatalf("list: %d %s", w.Code, w.Body)
	}
	return decode(t, w)["items"].([]any)
}

func wantCode(t *testing.T, e *authEnv, u acctUser, method, path, body string, status int, code string) map[string]any {
	t.Helper()
	w := u.call(e, method, path, body)
	if w.Code != status {
		t.Fatalf("%s %s: %d %s, want %d %s", method, path, w.Code, w.Body, status, code)
	}
	p := decode(t, w)
	if p["code"] != code {
		t.Fatalf("%s %s: code %v, want %s", method, path, p["code"], code)
	}
	return p
}

func TestEnvelopesHTTP_RequireOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "new@example.com")
	wantCode(t, e, u, http.MethodGet, "/envelopes", "", http.StatusForbidden, "ONBOARDING_REQUIRED")
}

func TestEnvelopesHTTP_CreateGetUpdateArchive(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")

	first := items(t, e, u)
	ff := first[0].(map[string]any)
	if len(first) != 1 || ff["isSystem"] != true || ff["kind"] != nil {
		t.Fatalf("new user: %v", first)
	}

	body := `{"name":"Liburan","kind":"SAVINGS","targetMinor":8000000,"targetDate":"2027-12-01","targetParts":[{"name":"Tiket","amountMinor":3000000,"paid":true}]}`
	w := u.call(e, http.MethodPost, "/envelopes", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	id := b["id"].(string)
	if b["targetDate"] != "2027-12-01" || b["total"].(map[string]any)["currency"] != "IDR" || b["cells"] != nil {
		t.Fatalf("created: %v", b)
	}

	w = u.call(e, http.MethodGet, "/envelopes/"+id, "")
	if w.Code != http.StatusOK {
		t.Fatalf("get: %d %s", w.Code, w.Body)
	}
	if cells, ok := decode(t, w)["cells"].([]any); !ok || len(cells) != 0 {
		t.Fatalf("detail needs an empty cells list: %s", w.Body)
	}

	w = u.call(e, http.MethodPatch, "/envelopes/"+id, `{"version":0,"name":"Bali"}`)
	b = decode(t, w)
	if w.Code != http.StatusOK || b["name"] != "Bali" {
		t.Fatalf("patch: %d %s", w.Code, w.Body)
	}
	if parts := b["targetParts"].([]any); len(parts) != 1 || parts[0].(map[string]any)["amountMinor"] != 3000000.0 || parts[0].(map[string]any)["paid"] != true {
		t.Fatalf("a patch without parts keeps them: %v", b["targetParts"])
	}
	wantCode(t, e, u, http.MethodPatch, "/envelopes/"+id, `{"version":0}`, http.StatusConflict, "VERSION_CONFLICT")
	p := wantCode(t, e, u, http.MethodPatch, "/envelopes/"+id, `{"name":"x"}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "version", "REQUIRED")
	wantCode(t, e, u, http.MethodPost, "/envelopes", `{"name":"bali","kind":"NEEDS"}`, http.StatusConflict, "NAME_TAKEN")
	wantCode(t, e, u, http.MethodPost, "/envelopes/"+ff["id"].(string)+"/archive", "", http.StatusConflict, "SYSTEM_ENVELOPE")

	other := onboardedUser(t, e, "other@example.com")
	wantCode(t, e, other, http.MethodGet, "/envelopes/"+id, "", http.StatusNotFound, "NOT_FOUND")
	wantCode(t, e, other, http.MethodPatch, "/envelopes/"+id, `{"version":1}`, http.StatusNotFound, "NOT_FOUND")
	wantCode(t, e, other, http.MethodPost, "/envelopes/"+id+"/archive", "", http.StatusNotFound, "NOT_FOUND")

	if w := u.call(e, http.MethodPost, "/envelopes/"+id+"/archive", ""); w.Code != http.StatusNoContent {
		t.Fatalf("archive: %d %s", w.Code, w.Body)
	}
	wantCode(t, e, u, http.MethodPost, "/envelopes/"+id+"/archive", "", http.StatusConflict, "ARCHIVED")
	if got := items(t, e, u); len(got) != 1 {
		t.Fatalf("after archive: %v", got)
	}
}

func TestAccountsHTTP_DetailHasCells(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")
	a := createWallet(t, e, u, walletBody)
	if a["cells"] != nil {
		t.Fatalf("create response has cells: %v", a)
	}
	w := u.call(e, http.MethodGet, "/accounts/"+a["id"].(string), "")
	if cells, ok := decode(t, w)["cells"].([]any); !ok || len(cells) != 0 {
		t.Fatalf("detail needs an empty cells list: %s", w.Body)
	}
}

// The period figures of FR-ENV-03 and FR-ENV-04 travel with every Budget.
func TestEnvelopesHTTP_PeriodFigures(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com") // DAILY income
	acc := fundedWallet(t, e, u, 100_000)

	w := u.call(e, http.MethodPost, "/envelopes", `{"name":"Makan","kind":"NEEDS","budgetPeriod":"DAILY","budgetLimitMinor":50000}`)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	id := decode(t, w)["id"].(string)
	postJournal(t, e, u, "/journals/expense", fmt.Sprintf(`{"accountId":%q,"envelopeId":%q,"amountMinor":20000,"occurredAt":%q}`,
		acc, id, e.now.UTC().Format(time.RFC3339)))

	today := e.now.In(time.FixedZone("WIB", 7*3600)).Format("2006-01-02")
	got := decode(t, u.call(e, http.MethodGet, "/envelopes/"+id, ""))
	window := got["window"].(map[string]any)
	if window["period"] != "DAILY" || window["start"] != today || window["end"] != today {
		t.Errorf("window = %v, want DAILY %s", window, today)
	}
	if got["spentMinor"] != float64(20_000) || got["remainingMinor"] != float64(30_000) {
		t.Errorf("spent %v remaining %v", got["spentMinor"], got["remainingMinor"])
	}
	if v, has := got["requiredPerPeriodMinor"]; !has || v != nil {
		t.Errorf("requiredPerPeriodMinor = %#v, want null", v)
	}
}

// BR-29: the list, the single read and /budget/current carry the same required figure.
func TestEnvelopesHTTP_RequiredPerPeriodIsTheSameEverywhere(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com") // DAILY income
	today := e.now.In(time.FixedZone("WIB", 7*3600))
	body := fmt.Sprintf(`{"name":"Liburan","kind":"SAVINGS","targetMinor":1000,"targetDate":%q}`, today.AddDate(0, 0, 3).Format("2006-01-02"))
	w := u.call(e, http.MethodPost, "/envelopes", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	created := decode(t, w)
	id := created["id"].(string)

	want := float64(250) // today and three more days: four periods
	if created["requiredPerPeriodMinor"] != want {
		t.Errorf("create: %v, want %v", created["requiredPerPeriodMinor"], want)
	}
	if got := decode(t, u.call(e, http.MethodGet, "/envelopes/"+id, ""))["requiredPerPeriodMinor"]; got != want {
		t.Errorf("single read: %v, want %v", got, want)
	}
	listed := false
	for _, it := range items(t, e, u) {
		if m := it.(map[string]any); m["id"] == id {
			listed = true
			if m["requiredPerPeriodMinor"] != want {
				t.Errorf("list: %v, want %v", m["requiredPerPeriodMinor"], want)
			}
		}
	}
	if !listed {
		t.Error("the Budget is missing from the list")
	}
	cur := decode(t, u.call(e, http.MethodGet, "/budget/current", ""))["envelopes"].([]any)
	if len(cur) != 1 || cur[0].(map[string]any)["requiredPerPeriodMinor"] != want {
		t.Errorf("current: %v, want %v", cur, want)
	}
}

// A target belongs to a SAVINGS Budget and a target date needs a target: 400, not 500.
func TestEnvelopesHTTP_TargetRules(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "rani@example.com")

	p := wantCode(t, e, u, http.MethodPost, "/envelopes", `{"name":"Makan","kind":"NEEDS","targetMinor":1000}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "targetMinor", "NOT_ALLOWED")
	p = wantCode(t, e, u, http.MethodPost, "/envelopes", `{"name":"Liburan","kind":"SAVINGS","targetDate":"2027-12-01"}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "targetDate", "NOT_ALLOWED")
	p = wantCode(t, e, u, http.MethodPost, "/envelopes", `{"name":"Liburan","kind":"SAVINGS","targetMinor":-5}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "targetMinor", "INVALID")

	needs := decode(t, u.call(e, http.MethodPost, "/envelopes", `{"name":"Makan","kind":"NEEDS"}`))["id"].(string)
	p = wantCode(t, e, u, http.MethodPatch, "/envelopes/"+needs, `{"version":0,"targetMinor":1000}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "targetMinor", "NOT_ALLOWED")
	savings := decode(t, u.call(e, http.MethodPost, "/envelopes", `{"name":"Liburan","kind":"SAVINGS"}`))["id"].(string)
	p = wantCode(t, e, u, http.MethodPatch, "/envelopes/"+savings, `{"version":0,"targetDate":"2027-12-01"}`, http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "targetDate", "NOT_ALLOWED")

	// Leaving SAVINGS drops the target, its date and the required figure.
	if w := u.call(e, http.MethodPatch, "/envelopes/"+savings, `{"version":0,"targetMinor":5000,"targetDate":"2027-12-01"}`); w.Code != http.StatusOK {
		t.Fatalf("set target: %d %s", w.Code, w.Body)
	}
	w := u.call(e, http.MethodPatch, "/envelopes/"+savings, `{"version":1,"kind":"WANTS"}`)
	got := decode(t, w)
	if w.Code != http.StatusOK || got["targetMinor"] != nil || got["targetDate"] != nil || got["requiredPerPeriodMinor"] != nil {
		t.Fatalf("kind change: %d %s", w.Code, w.Body)
	}
}
