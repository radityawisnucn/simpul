package httpapi_test

import (
	"net/http"
	"net/http/httptest"
	"reflect"
	"testing"
)

func TestPatchMe(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
	access := reg["accessToken"].(string)
	patch := func(body string) *httptest.ResponseRecorder {
		return send(e.r, http.MethodPatch, "/api/v1/me", body, "Authorization", "Bearer "+access)
	}

	w := patch(`{"locale":"en","displayName":" Dewi ","incomeFrequency":"BIWEEKLY","incomeAnchor":"2026-12-18"}`)
	if w.Code != http.StatusOK {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	me := decode(t, w)
	if me["locale"] != "en" || me["displayName"] != "Dewi" || me["incomeFrequency"] != "BIWEEKLY" || me["incomeAnchor"] != "2026-12-18" {
		t.Fatalf("patch body = %v", me)
	}
	got := decode(t, send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access))
	if !reflect.DeepEqual(got, me) {
		t.Fatalf("GET /auth/me = %v, want %v", got, me)
	}

	if w := patch(`{}`); w.Code != http.StatusOK || !reflect.DeepEqual(decode(t, w), me) {
		t.Fatalf("empty body: %d %s", w.Code, w.Body)
	}

	for name, c := range map[string]struct{ body, field, code string }{
		"locale":     {`{"locale":"fr"}`, "locale", "INVALID"},
		"timezone":   {`{"timezone":"Mars/Base"}`, "timezone", "INVALID"},
		"blank name": {`{"displayName":"  "}`, "displayName", "REQUIRED"},
	} {
		t.Run(name, func(t *testing.T) {
			p := wantProblem(t, patch(c.body), http.StatusBadRequest, "VALIDATION_FAILED")
			if want := []any{map[string]any{"field": c.field, "code": c.code}}; !reflect.DeepEqual(p["errors"], want) {
				t.Fatalf("errors = %v", p["errors"])
			}
		})
	}
	wantProblem(t, patch(`{"locale":7}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantProblem(t, send(e.r, http.MethodPatch, "/api/v1/me", `{"locale":"en"}`), http.StatusUnauthorized, "UNAUTHENTICATED")
}

func TestPatchMe_DemoBeforeOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	demo := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))
	if demo["user"].(map[string]any)["isOnboarded"] != false {
		t.Fatalf("demo user: %v", demo["user"])
	}
	w := send(e.r, http.MethodPatch, "/api/v1/me", `{"locale":"en"}`, "Authorization", "Bearer "+demo["accessToken"].(string))
	if w.Code != http.StatusOK || decode(t, w)["locale"] != "en" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
}

func TestPatchMe_FrequencyNeedsAnAnchor(t *testing.T) {
	e := newAuthEnv(t, true)
	demo := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))
	w := send(e.r, http.MethodPatch, "/api/v1/me", `{"incomeFrequency":"WEEKLY"}`, "Authorization", "Bearer "+demo["accessToken"].(string))
	p := wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
	if want := []any{map[string]any{"field": "incomeAnchor", "code": "REQUIRED"}}; !reflect.DeepEqual(p["errors"], want) {
		t.Fatalf("errors = %v", p["errors"])
	}
}

func TestPatchMe_NullCountsAsAbsent(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
	access := reg["accessToken"].(string)
	before := decode(t, send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access))

	w := send(e.r, http.MethodPatch, "/api/v1/me", `{"locale":null,"displayName":null,"incomeAnchor":null}`, "Authorization", "Bearer "+access)
	if w.Code != http.StatusOK || !reflect.DeepEqual(decode(t, w), before) {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
}
