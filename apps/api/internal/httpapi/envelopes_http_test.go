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

	body := `{"name":"Liburan","kind":"SAVINGS","targetMinor":8000000,"targetDate":"2027-12-01"}`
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
	if w.Code != http.StatusOK || decode(t, w)["name"] != "Bali" {
		t.Fatalf("patch: %d %s", w.Code, w.Body)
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
