package httpapi_test

import (
	"net/http"
	"testing"

	"github.com/google/uuid"
)

func TestSpacesHTTP_CreateSwitchAndIsolate(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	createWallet(t, e, u, walletBody)

	w := u.call(e, http.MethodPost, "/spaces", `{"name":"Usaha"}`)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	id := decode(t, w)["id"].(string)
	wantFieldError(t, wantProblem(t, u.call(e, http.MethodPost, "/spaces", `{"name":" "}`), http.StatusBadRequest, "VALIDATION_FAILED"), "name", "REQUIRED")

	login := `{"email":"a@mail.com","password":"` + testPassword + `"}`
	cookie := "simpul_refresh=" + refreshCookie(t, send(e.r, http.MethodPost, "/api/v1/auth/login", login, "X-Client", "web")).Value
	body := `{"spaceId":"` + id + `"}`
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/space", body, "X-Client", "web", "Cookie", cookie), http.StatusForbidden, "FORBIDDEN")
	web := []string{"X-Client", "web", "X-Requested-With", "simpul", "Origin", appOrigin, "Cookie", cookie}
	w = send(e.r, http.MethodPost, "/api/v1/auth/space", body, web...)
	if w.Code != http.StatusOK {
		t.Fatalf("switch: %d %s", w.Code, w.Body)
	}
	if refreshCookie(t, w).Value == "" {
		t.Fatal("no new cookie")
	}
	b := decode(t, w)
	me := b["user"].(map[string]any)
	if me["id"] != id || me["spaceName"] != "Usaha" || me["isOnboarded"] != false {
		t.Fatalf("me = %v", me)
	}

	// Its own setup and none of the main Space's money.
	in := acctUser{token: b["accessToken"].(string)}
	wantProblem(t, in.call(e, http.MethodGet, "/accounts", ""), http.StatusForbidden, "ONBOARDING_REQUIRED")
	if _, err := e.pool.Exec(t.Context(), `UPDATE users SET is_onboarded = true, income_frequency = 'DAILY' WHERE id = $1`, id); err != nil {
		t.Fatal(err)
	}
	if groups := decode(t, in.call(e, http.MethodGet, "/accounts", ""))["groups"].([]any); len(groups) != 0 {
		t.Fatalf("the Space sees another Space's Wallets: %v", groups)
	}
	wantProblem(t, in.call(e, http.MethodDelete, "/me", `{"password":"`+testPassword+`"}`), http.StatusForbidden, "SPACE_RESTRICTED")
}

func TestUpdateAccountHTTP_CardDesign(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := createWallet(t, e, u, walletBody)
	if v, ok := acc["cardDesign"]; !ok || v != nil {
		t.Fatalf("cardDesign = %v, present %v", v, ok)
	}
	w := u.call(e, http.MethodPatch, "/accounts/"+acc["id"].(string), `{"version":0,"cardDesign":"jago-card-landscape"}`)
	if w.Code != http.StatusOK || decode(t, w)["cardDesign"] != "jago-card-landscape" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
}

func TestSampleSpaceHTTP_MakeOpenRemove(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	createWallet(t, e, u, walletBody)

	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/spaces/sample", "", "Authorization", "Bearer "+u.token), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	w := send(e.r, http.MethodPost, "/api/v1/spaces/sample", "", "Authorization", "Bearer "+u.token, "Idempotency-Key", uuid.NewString())
	if w.Code != http.StatusCreated {
		t.Fatalf("sample: %d %s", w.Code, w.Body)
	}
	sp := decode(t, w)
	if sp["isSample"] != true || sp["isOnboarded"] != true {
		t.Fatalf("space = %v", sp)
	}
	id := sp["id"].(string)

	own := decode(t, u.call(e, http.MethodPost, "/spaces", `{"name":"Usaha"}`))["id"].(string)
	// The main Space is the account; any other can go.
	main := decode(t, u.call(e, http.MethodGet, "/spaces", ""))["items"].([]any)[0].(map[string]any)["id"].(string)
	wantProblem(t, u.call(e, http.MethodDelete, "/spaces/"+main, ""), http.StatusForbidden, "SPACE_RESTRICTED")
	other := onboardedUser(t, e, "b@mail.com")
	wantProblem(t, other.call(e, http.MethodDelete, "/spaces/"+id, ""), http.StatusNotFound, "NOT_FOUND")
	for _, sp := range []string{id, own} {
		if w := u.call(e, http.MethodDelete, "/spaces/"+sp, ""); w.Code != http.StatusNoContent {
			t.Fatalf("remove: %d %s", w.Code, w.Body)
		}
	}
	if items := decode(t, u.call(e, http.MethodGet, "/spaces", ""))["items"].([]any); len(items) != 1 {
		t.Fatalf("spaces left: %v", items)
	}
	if groups := decode(t, u.call(e, http.MethodGet, "/accounts", ""))["groups"].([]any); len(groups) != 1 {
		t.Fatalf("own Wallets: %v", groups)
	}
}
