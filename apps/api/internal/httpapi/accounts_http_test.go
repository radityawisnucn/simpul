package httpapi_test

import (
	"context"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/google/uuid"
)

type acctUser struct {
	id    uuid.UUID
	token string
}

// onboardedUser registers a user and flips the onboarding flag by SQL (the onboarding endpoint is a later ticket).
func onboardedUser(t *testing.T, e *authEnv, email string) acctUser {
	t.Helper()
	u := registerUser(t, e, email)
	if _, err := e.pool.Exec(context.Background(),
		`UPDATE users SET is_onboarded = true, income_frequency = 'DAILY' WHERE id = $1`, u.id); err != nil {
		t.Fatal(err)
	}
	return u
}

func registerUser(t *testing.T, e *authEnv, email string) acctUser {
	t.Helper()
	body := fmt.Sprintf(`{"email":%q,"password":%q,"displayName":"Rani"}`, email, testPassword)
	w := send(e.r, http.MethodPost, "/api/v1/auth/register", body, "X-Client", "android")
	if w.Code != http.StatusCreated {
		t.Fatalf("register: %d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	return acctUser{id: uuid.MustParse(b["user"].(map[string]any)["id"].(string)), token: b["accessToken"].(string)}
}

// call sends a fresh Idempotency-Key, which every endpoint that creates a journal needs and others ignore.
func (u acctUser) call(e *authEnv, method, path, body string) *httptest.ResponseRecorder {
	return u.callWithKey(e, uuid.NewString(), method, path, body)
}

func (u acctUser) callWithKey(e *authEnv, key, method, path, body string) *httptest.ResponseRecorder {
	return send(e.r, method, "/api/v1"+path, body, "Authorization", "Bearer "+u.token, "X-Client", "android", "Idempotency-Key", key)
}

func (u acctUser) callWithoutKey(e *authEnv, method, path, body string) *httptest.ResponseRecorder {
	return send(e.r, method, "/api/v1"+path, body, "Authorization", "Bearer "+u.token, "X-Client", "android")
}

const walletBody = `{"name":"Tabungan","type":"BANK","institutionCode":"jago","institutionName":"Bank Jago","currency":"IDR","isBudgeted":true}`

func createWallet(t *testing.T, e *authEnv, u acctUser, body string) map[string]any {
	t.Helper()
	w := u.call(e, http.MethodPost, "/accounts", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("create wallet: %d %s", w.Code, w.Body)
	}
	return decode(t, w)
}

func wantFieldError(t *testing.T, p map[string]any, field, code string) {
	t.Helper()
	errs, _ := p["errors"].([]any)
	for _, e := range errs {
		m := e.(map[string]any)
		if m["field"] == field && m["code"] == code {
			return
		}
	}
	t.Fatalf("no field error %s/%s in %v", field, code, p)
}

// TC-API-008, plus the guard order through the full router: requireUser, then requireOnboarded, then the handler.
func TestAccountsHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	id := uuid.New().String()
	routes := []struct{ method, path, body string }{
		{http.MethodGet, "/accounts", ""},
		{http.MethodPost, "/accounts", walletBody},
		{http.MethodGet, "/accounts/" + id, ""},
		{http.MethodPatch, "/accounts/" + id, `{"version":0}`},
		{http.MethodPost, "/accounts/" + id + "/archive", ""},
	}
	for _, rt := range routes {
		name := rt.method + " " + rt.path
		t.Run("no token "+name, func(t *testing.T) {
			wantProblem(t, send(e.r, rt.method, "/api/v1"+rt.path, rt.body, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		})
	}

	fresh := registerUser(t, e, "fresh@mail.com")
	for _, rt := range routes {
		t.Run("not onboarded "+rt.method+" "+rt.path, func(t *testing.T) {
			w := fresh.call(e, rt.method, rt.path, rt.body)
			p := wantProblem(t, w, http.StatusForbidden, "ONBOARDING_REQUIRED")
			if ct := w.Header().Get("Content-Type"); ct != "application/problem+json" {
				t.Fatalf("Content-Type = %q", ct)
			}
			if p["requestId"] == nil || p["requestId"] == "" {
				t.Fatalf("no requestId: %v", p)
			}
		})
	}

	// The same user passes the guard and reaches the handler once onboarded.
	if _, err := e.pool.Exec(context.Background(),
		`UPDATE users SET is_onboarded = true, income_frequency = 'DAILY' WHERE id = $1`, fresh.id); err != nil {
		t.Fatal(err)
	}
	if w := fresh.call(e, http.MethodGet, "/accounts", ""); w.Code != http.StatusOK {
		t.Fatalf("onboarded list: %d %s", w.Code, w.Body)
	}
	if w := fresh.call(e, http.MethodPost, "/accounts", walletBody); w.Code != http.StatusCreated {
		t.Fatalf("onboarded create: %d %s", w.Code, w.Body)
	}
}

func TestAccountsHTTP_CreateGetListUpdateArchive(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")

	cw := u.call(e, http.MethodPost, "/accounts", walletBody)
	if cw.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", cw.Code, cw.Body)
	}
	if ct := cw.Header().Get("Content-Type"); ct != "application/json" {
		t.Fatalf("Content-Type = %q", ct)
	}
	a := decode(t, cw)
	bal := a["balance"].(map[string]any)
	if bal["amountMinor"] != float64(0) || bal["currency"] != "IDR" || a["version"] != float64(0) {
		t.Fatalf("body = %v", a)
	}
	if v, ok := a["parentAccountId"]; !ok || v != nil {
		t.Fatalf("parentAccountId = %v (present %v), want null", v, ok)
	}
	if _, ok := a["pockets"]; ok {
		t.Fatalf("a Wallet without Pockets has no pockets key: %v", a)
	}
	if a["name"] != "Tabungan" || a["type"] != "BANK" || a["institutionCode"] != "jago" || a["institutionName"] != "Bank Jago" ||
		a["isBudgeted"] != true || a["isArchived"] != false || a["color"] != "#1F6FEB" || a["sortOrder"] != float64(0) || a["createdAt"] == nil {
		t.Fatalf("body = %v", a)
	}
	id := a["id"].(string)

	g := u.call(e, http.MethodGet, "/accounts/"+id, "")
	if g.Code != http.StatusOK || decode(t, g)["id"] != id {
		t.Fatalf("get: %d %s", g.Code, g.Body)
	}

	l := decode(t, u.call(e, http.MethodGet, "/accounts", ""))
	groups := l["groups"].([]any)
	if len(groups) != 1 {
		t.Fatalf("list = %v", l)
	}
	grp := groups[0].(map[string]any)
	if grp["institutionCode"] != "jago" || grp["institutionName"] != "Bank Jago" || len(grp["accounts"].([]any)) != 1 {
		t.Fatalf("group = %v", grp)
	}
	wantMoney := func(name string, v any) {
		t.Helper()
		ms := v.([]any)
		if len(ms) != 1 || ms[0].(map[string]any)["amountMinor"] != float64(0) || ms[0].(map[string]any)["currency"] != "IDR" {
			t.Fatalf("%s = %v", name, v)
		}
	}
	wantMoney("subtotals", grp["subtotals"])
	wantMoney("totals", l["totals"])

	p := u.call(e, http.MethodPatch, "/accounts/"+id, `{"version":0,"name":"Tabungan utama","color":"#34C759","sortOrder":2}`)
	if p.Code != http.StatusOK {
		t.Fatalf("patch: %d %s", p.Code, p.Body)
	}
	if got := decode(t, p); got["name"] != "Tabungan utama" || got["color"] != "#34C759" || got["sortOrder"] != float64(2) || got["version"] != float64(1) || got["institutionName"] != "Bank Jago" {
		t.Fatalf("patched = %v", got)
	}

	if w := u.call(e, http.MethodPost, "/accounts/"+id+"/archive", ""); w.Code != http.StatusNoContent || w.Body.Len() != 0 {
		t.Fatalf("archive: %d %s", w.Code, w.Body)
	}
	empty := decode(t, u.call(e, http.MethodGet, "/accounts", ""))
	if len(empty["groups"].([]any)) != 0 || len(empty["totals"].([]any)) != 0 {
		t.Fatalf("list after archive = %v", empty)
	}
	all := decode(t, u.call(e, http.MethodGet, "/accounts?includeArchived=true", ""))
	if len(all["groups"].([]any)) != 1 {
		t.Fatalf("includeArchived list = %v", all)
	}
}

func TestAccountsHTTP_PocketFlow(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	wallet := createWallet(t, e, u, walletBody)
	wid := wallet["id"].(string)

	cp := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Liburan","parentAccountId":%q}`, wid))
	if cp.Code != http.StatusCreated {
		t.Fatalf("create pocket: %d %s", cp.Code, cp.Body)
	}
	pocket := decode(t, cp)
	if pocket["parentAccountId"] != wid || pocket["institutionName"] != "Bank Jago" || pocket["type"] != "BANK" {
		t.Fatalf("pocket = %v", pocket)
	}
	if _, ok := pocket["pockets"]; ok {
		t.Fatalf("a Pocket has no pockets key: %v", pocket)
	}

	l := decode(t, u.call(e, http.MethodGet, "/accounts", ""))
	w0 := l["groups"].([]any)[0].(map[string]any)["accounts"].([]any)[0].(map[string]any)
	pockets, ok := w0["pockets"].([]any)
	if !ok || len(pockets) != 1 || pockets[0].(map[string]any)["id"] != pocket["id"] {
		t.Fatalf("wallet = %v", w0)
	}
	if g := decode(t, u.call(e, http.MethodGet, "/accounts/"+wid, "")); len(g["pockets"].([]any)) != 1 {
		t.Fatalf("get wallet = %v", g)
	}

	w := u.call(e, http.MethodPatch, "/accounts/"+pocket["id"].(string), `{"version":0,"institutionName":"Other"}`)
	wantFieldError(t, wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED"), "institutionName", "NOT_ALLOWED")
}

func TestAccountsHTTP_ErrorCodes(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")

	t.Run("currency mismatch", func(t *testing.T) {
		w := u.call(e, http.MethodPost, "/accounts", `{"name":"Dollar","type":"BANK","institutionName":"Wise","currency":"USD","isBudgeted":true}`)
		wantProblem(t, w, http.StatusBadRequest, "CURRENCY_MISMATCH")
	})

	wallet := createWallet(t, e, u, walletBody)
	id := wallet["id"].(string)

	t.Run("name taken", func(t *testing.T) {
		wantProblem(t, u.call(e, http.MethodPost, "/accounts", walletBody), http.StatusConflict, "NAME_TAKEN")
	})
	t.Run("version conflict", func(t *testing.T) {
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+id, `{"version":7,"name":"Baru"}`), http.StatusConflict, "VERSION_CONFLICT")
	})
	t.Run("blank institution code", func(t *testing.T) {
		w := u.call(e, http.MethodPost, "/accounts", `{"name":"X","type":"BANK","institutionCode":" ","institutionName":"Bank Jago","currency":"IDR","isBudgeted":true}`)
		wantFieldError(t, wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED"), "institutionCode", "INVALID")
	})
	t.Run("malformed json", func(t *testing.T) {
		wantProblem(t, u.call(e, http.MethodPost, "/accounts", `{"name":`), http.StatusBadRequest, "VALIDATION_FAILED")
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+id, `not json`), http.StatusBadRequest, "VALIDATION_FAILED")
	})
	t.Run("non-uuid id", func(t *testing.T) {
		wantProblem(t, u.call(e, http.MethodGet, "/accounts/nope", ""), http.StatusBadRequest, "VALIDATION_FAILED")
		wantProblem(t, u.call(e, http.MethodPost, "/accounts/nope/archive", ""), http.StatusBadRequest, "VALIDATION_FAILED")
	})
	t.Run("sortOrder is int32", func(t *testing.T) {
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+id, `{"version":0,"sortOrder":4294967296}`), http.StatusBadRequest, "VALIDATION_FAILED")
		w := u.call(e, http.MethodPatch, "/accounts/"+id, `{"version":0,"sortOrder":2147483647}`)
		if w.Code != http.StatusOK {
			t.Fatalf("max int32 sortOrder: %d %s", w.Code, w.Body)
		}
		if got := decode(t, w); got["sortOrder"] != float64(2147483647) || got["version"] != float64(1) {
			t.Fatalf("patched = %v", got)
		}
	})
	t.Run("version is required, zero is valid, non-integer is rejected", func(t *testing.T) {
		fresh := createWallet(t, e, u, `{"name":"Dompet","type":"CASH","institutionName":"Cash","currency":"IDR","isBudgeted":false}`)
		fid := fresh["id"].(string)
		w := u.call(e, http.MethodPatch, "/accounts/"+fid, `{"name":"Tanpa versi"}`)
		wantFieldError(t, wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED"), "version", "REQUIRED")
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+fid, `{"version":null,"name":"Null"}`), http.StatusBadRequest, "VALIDATION_FAILED")
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+fid, `{"version":1.5,"name":"Pecahan"}`), http.StatusBadRequest, "VALIDATION_FAILED")
		wantProblem(t, u.call(e, http.MethodPatch, "/accounts/"+fid, `{"version":"0","name":"Teks"}`), http.StatusBadRequest, "VALIDATION_FAILED")
		if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+fid, "")); got["name"] != "Dompet" || got["version"] != float64(0) {
			t.Fatalf("rejected patches changed the account: %v", got)
		}
		if w := u.call(e, http.MethodPatch, "/accounts/"+fid, `{"version":0,"name":"Dompet baru"}`); w.Code != http.StatusOK || decode(t, w)["version"] != float64(1) {
			t.Fatalf("version 0 patch: %d %s", w.Code, w.Body)
		}
	})
	t.Run("not empty", func(t *testing.T) {
		if _, err := e.pool.Exec(context.Background(), `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, id); err != nil {
			t.Fatal(err)
		}
		wantProblem(t, u.call(e, http.MethodPost, "/accounts/"+id+"/archive", ""), http.StatusConflict, "ACCOUNT_NOT_EMPTY")
		if _, err := e.pool.Exec(context.Background(), `UPDATE accounts SET balance_minor = 0 WHERE id = $1`, id); err != nil {
			t.Fatal(err)
		}
	})
	t.Run("archived", func(t *testing.T) {
		if w := u.call(e, http.MethodPost, "/accounts/"+id+"/archive", ""); w.Code != http.StatusNoContent {
			t.Fatalf("archive: %d %s", w.Code, w.Body)
		}
		wantProblem(t, u.call(e, http.MethodPost, "/accounts/"+id+"/archive", ""), http.StatusConflict, "ARCHIVED")
	})
	t.Run("limit reached", func(t *testing.T) {
		w := send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android")
		if w.Code != http.StatusCreated {
			t.Fatalf("demo: %d %s", w.Code, w.Body)
		}
		b := decode(t, w)
		demo := acctUser{id: uuid.MustParse(b["user"].(map[string]any)["id"].(string)), token: b["accessToken"].(string)}
		if _, err := e.pool.Exec(context.Background(), `UPDATE users SET is_onboarded = true, income_frequency = 'DAILY' WHERE id = $1`, demo.id); err != nil {
			t.Fatal(err)
		}
		if _, err := e.pool.Exec(context.Background(),
			`INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
			 SELECT $1, 'W' || n, 'BANK', 'BCA', 'IDR', true FROM generate_series(1, 20) n`, demo.id); err != nil {
			t.Fatal(err)
		}
		wantProblem(t, demo.call(e, http.MethodPost, "/accounts", strings.Replace(walletBody, `"isBudgeted":true`, `"isBudgeted":false`, 1)), http.StatusConflict, "LIMIT_REACHED")
	})
}

// TC-API-025: another user's ids look like unknown ids, and nothing changes.
func TestAccountsHTTP_ForeignIdsAre404(t *testing.T) {
	e := newAuthEnv(t, true)
	a := onboardedUser(t, e, "a@mail.com")
	b := onboardedUser(t, e, "b@mail.com")
	wallet := createWallet(t, e, a, walletBody)
	id := wallet["id"].(string)

	wantProblem(t, b.call(e, http.MethodGet, "/accounts/"+id, ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, b.call(e, http.MethodPatch, "/accounts/"+id, `{"version":0,"name":"Hacked"}`), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, b.call(e, http.MethodPost, "/accounts/"+id+"/archive", ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, b.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Spy","parentAccountId":%q}`, id)), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, a.call(e, http.MethodGet, "/accounts/"+uuid.NewString(), ""), http.StatusNotFound, "NOT_FOUND")

	got := decode(t, a.call(e, http.MethodGet, "/accounts/"+id, ""))
	if got["name"] != "Tabungan" || got["version"] != float64(0) || got["isArchived"] != false {
		t.Fatalf("A's account changed: %v", got)
	}
	if _, ok := got["pockets"]; ok {
		t.Fatalf("a foreign Pocket was created: %v", got)
	}
}

func TestAccountsHTTP_CreateNeedsAnIdempotencyKey(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	key := uuid.NewString()

	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/accounts", walletBody), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	first := u.callWithKey(e, key, http.MethodPost, "/accounts", walletBody)
	again := u.callWithKey(e, key, http.MethodPost, "/accounts", walletBody)
	if first.Code != http.StatusCreated || again.Code != http.StatusCreated || first.Body.String() != again.Body.String() {
		t.Fatalf("replay: %d %s / %d %s", first.Code, first.Body, again.Code, again.Body)
	}
	groups := decode(t, u.call(e, http.MethodGet, "/accounts", ""))["groups"].([]any)
	if len(groups) != 1 || len(groups[0].(map[string]any)["accounts"].([]any)) != 1 {
		t.Errorf("the replay created a second account: %v", groups)
	}
	other := `{"name":"Lain","type":"BANK","institutionName":"Bank Jago","currency":"IDR","isBudgeted":true}`
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/accounts", other), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	// A stored key is answered before the body is validated.
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/accounts", `{"name":"","type":"BANK","institutionName":"Bank Jago","currency":"IDR","isBudgeted":true}`),
		http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")

	p := wantProblem(t, u.callWithKey(e, uuid.Nil.String(), http.MethodPost, "/accounts", other), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "Idempotency-Key", "INVALID")
	groups = decode(t, u.call(e, http.MethodGet, "/accounts", ""))["groups"].([]any)
	if len(groups[0].(map[string]any)["accounts"].([]any)) != 1 {
		t.Errorf("the all-zero key created an account: %v", groups)
	}
}

func TestAccountsHTTP_OpeningBalanceAndFirstPocket(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	money := func(a map[string]any) float64 { return a["balance"].(map[string]any)["amountMinor"].(float64) }

	wallet := fundedWallet(t, e, u, 500_000)
	if got := money(decode(t, u.call(e, http.MethodGet, "/accounts/"+wallet, ""))); got != 500_000 {
		t.Fatalf("wallet balance = %v, want the opening balance", got)
	}

	w := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Harian","parentAccountId":%q}`, wallet))
	if w.Code != http.StatusCreated {
		t.Fatalf("pocket: %d %s", w.Code, w.Body)
	}
	if got := money(decode(t, w)); got != 500_000 {
		t.Errorf("pocket balance = %v, want the Wallet's money moved in", got)
	}
	detail := decode(t, u.call(e, http.MethodGet, "/accounts/"+wallet, ""))
	if money(detail) != 500_000 || money(detail["pockets"].([]any)[0].(map[string]any)) != 500_000 {
		t.Errorf("wallet detail = %v", detail)
	}

	bad := u.call(e, http.MethodPost, "/accounts", `{"name":"X","type":"BANK","institutionName":"Y","currency":"IDR","isBudgeted":true,"openingBalanceMinor":-1}`)
	wantFieldError(t, wantProblem(t, bad, http.StatusBadRequest, "VALIDATION_FAILED"), "openingBalanceMinor", "INVALID")
}

func TestAccountsHTTP_PatchRejectsUnknownInstitutionCode(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	wid := createWallet(t, e, u, walletBody)["id"].(string)
	if cp := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Liburan","parentAccountId":%q}`, wid)); cp.Code != http.StatusCreated {
		t.Fatalf("create pocket: %d %s", cp.Code, cp.Body)
	}
	before := u.call(e, http.MethodGet, "/accounts/"+wid, "").Body.String()

	w := u.call(e, http.MethodPatch, "/accounts/"+wid, `{"version":0,"institutionName":"Other","institutionCode":"nope"}`)
	wantFieldError(t, wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED"), "institutionCode", "UNKNOWN")
	if after := u.call(e, http.MethodGet, "/accounts/"+wid, "").Body.String(); after != before {
		t.Errorf("Wallet or Pockets changed:\nbefore %s\nafter  %s", before, after)
	}
}
