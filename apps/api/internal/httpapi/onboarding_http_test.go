package httpapi_test

import (
	"net/http"
	"testing"
)

func TestCatalogHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/onboarding/catalog", "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")

	// A user who has not finished setup must reach it.
	u := registerUser(t, e, "setup@mail.com")
	w := u.call(e, http.MethodGet, "/onboarding/catalog", "")
	if w.Code != http.StatusOK {
		t.Fatalf("catalog: %d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	list, _ := b["institutions"].([]any)
	if len(list) == 0 {
		t.Fatalf("no institutions: %v", b)
	}
	byCode := map[string]map[string]any{}
	for _, it := range list {
		m := it.(map[string]any)
		byCode[m["code"].(string)] = m
	}
	if j := byCode["jago"]; j == nil || j["budgeted"] != true || j["type"] != "BANK" || j["currency"] != "IDR" || j["name"] != "Jago" {
		t.Errorf("jago = %v", j)
	}
	if by := byCode["bybit"]; by == nil || by["budgeted"] != false || by["currency"] != "USD" || by["type"] != "EWALLET" {
		t.Errorf("bybit = %v", by)
	}
	cur, _ := b["currencies"].([]any)
	if len(cur) != 2 || cur[0] != "IDR" || cur[1] != "USD" {
		t.Errorf("currencies = %v", b["currencies"])
	}
}
