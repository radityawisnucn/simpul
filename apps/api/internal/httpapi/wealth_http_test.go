package httpapi_test

import (
	"context"
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

const stockBody = `{"assetClass":"STOCK","name":"Bank Central Asia","symbol":"BBCA","quantity":"250","avgBuyPrice":"4000","currentPrice":"4510.5","quoteCurrency":"IDR"}`

func TestAssetsHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	id := uuid.New().String()
	routes := []struct{ method, path, body string }{
		{http.MethodGet, "/assets", ""},
		{http.MethodPost, "/assets", stockBody},
		{http.MethodPatch, "/assets/" + id, `{"version":0}`},
		{http.MethodPost, "/assets/" + id + "/archive", ""},
		{http.MethodGet, "/wealth/summary", ""},
	}
	for _, rt := range routes {
		t.Run("no token "+rt.method+" "+rt.path, func(t *testing.T) {
			wantProblem(t, send(e.r, rt.method, "/api/v1"+rt.path, rt.body, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		})
	}
	fresh := registerUser(t, e, "fresh@mail.com")
	for _, rt := range routes {
		t.Run("not onboarded "+rt.method+" "+rt.path, func(t *testing.T) {
			wantProblem(t, fresh.call(e, rt.method, rt.path, rt.body), http.StatusForbidden, "ONBOARDING_REQUIRED")
		})
	}
}

func TestAssetsHTTP_CreateListUpdateArchive(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")

	w := u.call(e, http.MethodPost, "/assets", stockBody)
	if w.Code != http.StatusCreated {
		t.Fatalf("create: %d %s", w.Code, w.Body)
	}
	a := decode(t, w)
	val := a["value"].(map[string]any)
	pnl := a["unrealizedPnl"].(map[string]any)
	if a["assetClass"] != "STOCK" || a["quantity"] != "250" || a["currentPrice"] != "4510.5" || a["avgBuyPrice"] != "4000" ||
		a["quoteCurrency"] != "IDR" || a["version"] != float64(0) || a["isArchived"] != false || a["maturityDate"] != nil ||
		val["amountMinor"] != float64(1_127_625) || pnl["amountMinor"] != float64(127_625) || a["unrealizedPnlPct"] != "12.8" {
		t.Fatalf("asset = %v", a)
	}
	if _, err := time.Parse(time.RFC3339, a["priceUpdatedAt"].(string)); err != nil {
		t.Errorf("priceUpdatedAt = %v", a["priceUpdatedAt"])
	}
	id := a["id"].(string)

	u.call(e, http.MethodPost, "/assets", `{"assetClass":"DEBT","name":"KPR","currentPrice":"900000","quoteCurrency":"IDR","maturityDate":"2040-01-31","interestRatePct":"7.25"}`)
	l := decode(t, u.call(e, http.MethodGet, "/assets", ""))
	groups := l["groups"].([]any)
	if len(groups) != 2 || groups[0].(map[string]any)["assetClass"] != "STOCK" || groups[1].(map[string]any)["assetClass"] != "DEBT" {
		t.Fatalf("groups = %v", l)
	}
	debt := groups[1].(map[string]any)["assets"].([]any)[0].(map[string]any)
	if debt["maturityDate"] != "2040-01-31" || debt["interestRatePct"] != "7.25" || debt["quantity"] != "1" || debt["cost"] != nil || debt["unrealizedPnl"] != nil {
		t.Errorf("debt = %v", debt)
	}
	if f := decode(t, u.call(e, http.MethodGet, "/assets?assetClass=DEBT", "")); len(f["groups"].([]any)) != 1 {
		t.Errorf("class filter = %v", f)
	}
	wantProblem(t, u.call(e, http.MethodGet, "/assets?assetClass=BOND", ""), http.StatusBadRequest, "VALIDATION_FAILED")

	p := u.call(e, http.MethodPatch, "/assets/"+id, `{"version":0,"currentPrice":"4600","avgBuyPrice":"","note":"hold"}`)
	if p.Code != http.StatusOK {
		t.Fatalf("patch: %d %s", p.Code, p.Body)
	}
	if got := decode(t, p); got["currentPrice"] != "4600" || got["version"] != float64(1) || got["avgBuyPrice"] != nil || got["cost"] != nil ||
		got["unrealizedPnl"] != nil || got["unrealizedPnlPct"] != nil || got["note"] != "hold" {
		t.Fatalf("patched = %v", got)
	}

	if w := u.call(e, http.MethodPost, "/assets/"+id+"/archive", ""); w.Code != http.StatusNoContent || w.Body.Len() != 0 {
		t.Fatalf("archive: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/assets/"+id+"/archive", ""), http.StatusConflict, "ARCHIVED")
	wantProblem(t, u.call(e, http.MethodPatch, "/assets/"+id, `{"version":2}`), http.StatusConflict, "ARCHIVED")
	if l := decode(t, u.call(e, http.MethodGet, "/assets?includeArchived=true", "")); len(l["groups"].([]any)) != 2 {
		t.Errorf("includeArchived = %v", l)
	}
	if l := decode(t, u.call(e, http.MethodGet, "/assets", "")); len(l["groups"].([]any)) != 1 {
		t.Errorf("active list = %v", l)
	}
}

func TestAssetsHTTP_Errors(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	id := decode(t, u.call(e, http.MethodPost, "/assets", stockBody))["id"].(string)

	p := wantProblem(t, u.call(e, http.MethodPost, "/assets", `{"assetClass":"DEBT","name":" ","quantity":"2","currentPrice":"x","quoteCurrency":"EUR","note":"`+fmt.Sprintf("%0141d", 0)+`"}`),
		http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "name", "REQUIRED")
	wantFieldError(t, p, "quantity", "INVALID")
	wantFieldError(t, p, "currentPrice", "INVALID")
	wantFieldError(t, p, "quoteCurrency", "INVALID")
	wantFieldError(t, p, "note", "TOO_LONG")

	wantProblem(t, u.call(e, http.MethodPost, "/assets", `{"assetClass":"STOCK"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantProblem(t, u.call(e, http.MethodPatch, "/assets/"+id, `{"name":"x"}`), http.StatusBadRequest, "VALIDATION_FAILED") // no version
	wantProblem(t, u.call(e, http.MethodPatch, "/assets/"+id, `{"version":9,"name":"x"}`), http.StatusConflict, "VERSION_CONFLICT")
	pm := wantProblem(t, u.call(e, http.MethodPatch, "/assets/"+id, `{"version":0,"maturityDate":"2030-01-01"}`), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, pm, "maturityDate", "NOT_ALLOWED")

	// Another user's id is a 404, not a 403 or 409.
	wantProblem(t, other.call(e, http.MethodPatch, "/assets/"+id, `{"version":0,"name":"x"}`), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, other.call(e, http.MethodPost, "/assets/"+id+"/archive", ""), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPatch, "/assets/"+uuid.NewString(), `{"version":0}`), http.StatusNotFound, "NOT_FOUND")
	if l := decode(t, other.call(e, http.MethodGet, "/assets", "")); len(l["groups"].([]any)) != 0 {
		t.Errorf("other user sees %v", l)
	}
}

func TestAssetsHTTP_Swap(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	a := decode(t, u.call(e, http.MethodPost, "/assets", stockBody))["id"].(string)
	b := decode(t, u.call(e, http.MethodPost, "/assets", `{"assetClass":"CRYPTO","name":"Coin","quantity":"1","currentPrice":"10","quoteCurrency":"IDR"}`))["id"].(string)
	body := fmt.Sprintf(`{"fromId":%q,"fromVersion":0,"fromQuantity":"1","toId":%q,"toVersion":0,"toQuantity":"2.5"}`, a, b)

	wantProblem(t, other.call(e, http.MethodPost, "/assets/swap", body), http.StatusNotFound, "NOT_FOUND")
	p := wantProblem(t, u.call(e, http.MethodPost, "/assets/swap", fmt.Sprintf(`{"fromId":%q,"fromQuantity":"1","toId":%q,"toQuantity":"1"}`, a, b)), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "fromVersion", "REQUIRED")
	w := u.call(e, http.MethodPost, "/assets/swap", body)
	if w.Code != http.StatusOK {
		t.Fatalf("swap: %d %s", w.Code, w.Body)
	}
	if to := decode(t, w)["to"].(map[string]any); to["quantity"] != "3.5" {
		t.Errorf("to = %v", to)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/assets/swap", body), http.StatusConflict, "VERSION_CONFLICT")
}

func TestAssetsHTTP_Sell(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	id := decode(t, u.call(e, http.MethodPost, "/assets", stockBody))["id"].(string)
	acct := decode(t, u.call(e, http.MethodPost, "/accounts", `{"name":"Kas","type":"CASH","institutionName":"Tunai","currency":"IDR","isBudgeted":true,"openingBalanceMinor":0}`))["id"].(string)
	path := "/assets/" + id + "/sell"
	body := fmt.Sprintf(`{"version":0,"quantity":"1","accountId":%q,"amountMinor":4500}`, acct)

	wantProblem(t, u.callWithoutKey(e, http.MethodPost, path, body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, path, body)
	if w.Code != http.StatusCreated {
		t.Fatalf("sell: %d %s", w.Code, w.Body)
	}
	first := w.Body.String()
	b := decode(t, w)
	if b["accountBalanceMinor"] != float64(4500) || b["asset"].(map[string]any)["quantity"] == "" {
		t.Errorf("sale = %v", b)
	}
	if w = u.callWithKey(e, key, http.MethodPost, path, body); w.Code != http.StatusCreated || w.Body.String() != first {
		t.Errorf("replay: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, path, body), http.StatusConflict, "VERSION_CONFLICT")
	// The history knows the type and refuses to void it.
	list := decode(t, u.call(e, http.MethodGet, "/journals?type=ASSET_SALE", ""))["items"].([]any)
	if len(list) != 1 {
		t.Fatalf("history = %v", list)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/journals/"+b["journalId"].(string)+"/reverse", ""), http.StatusConflict, "NOT_REVERSIBLE")
}

func TestAssetsHTTP_LimitReached(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	if _, err := e.pool.Exec(context.Background(), `INSERT INTO assets (user_id, asset_class, name, quantity, current_price, quote_currency)
		SELECT $1, 'GOLD', 'g' || i, 1, 1, 'IDR' FROM generate_series(1, 100) i`, u.id); err != nil {
		t.Fatal(err)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/assets", stockBody), http.StatusConflict, "LIMIT_REACHED")
}

func TestWealthSummaryHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	createWallet(t, e, u, `{"name":"Tabungan","type":"BANK","institutionName":"BCA","currency":"IDR","isBudgeted":false}`)
	usdWallet(t, e, u)
	if _, err := e.pool.Exec(context.Background(), `UPDATE accounts SET balance_minor = CASE WHEN currency = 'USD' THEN 1234 ELSE 1000000 END WHERE user_id = $1`, u.id); err != nil {
		t.Fatal(err)
	}
	u.call(e, http.MethodPost, "/assets", stockBody)
	u.call(e, http.MethodPost, "/assets", `{"assetClass":"CRYPTO","name":"BTC","quantity":"0.5","avgBuyPrice":"80","currentPrice":"100","quoteCurrency":"USD"}`)
	u.call(e, http.MethodPost, "/assets", `{"assetClass":"DEBT","name":"Loan","currentPrice":"200000","quoteCurrency":"IDR"}`)

	// A USD figure needs a rate: 503 until one is stored.
	wantProblem(t, u.call(e, http.MethodGet, "/wealth/summary", ""), http.StatusServiceUnavailable, "FX_UNAVAILABLE")
	seedFxRate(t, e, 1, "18500")

	w := u.call(e, http.MethodGet, "/wealth/summary?displayCurrency=IDR", "")
	if w.Code != http.StatusOK {
		t.Fatalf("summary: %d %s", w.Code, w.Body)
	}
	s := decode(t, w)
	money := func(k string) float64 { return s[k].(map[string]any)["amountMinor"].(float64) }
	// accounts 1,000,000 + 228,290; investments 1,127,625 + 925,000; debts 200,000.
	if money("accountsTotal") != 1_228_290 || money("totalInvestments") != 2_052_625 || money("debts") != 200_000 || money("netWorth") != 3_080_915 ||
		s["displayCurrency"] != "IDR" {
		t.Fatalf("summary = %v", s)
	}
	fxs := s["fx"].(map[string]any)
	if fxs["rate"] != "18500" || fxs["stale"] != false || fxs["rateDate"] == nil {
		t.Errorf("fx = %v", fxs)
	}
	if _, err := time.Parse(time.RFC3339, fxs["rateFetchedAt"].(string)); err != nil {
		t.Errorf("rateFetchedAt = %v", fxs["rateFetchedAt"])
	}
	alloc := s["allocation"].([]any)
	if len(alloc) != 2 || alloc[0].(map[string]any)["assetClass"] != "STOCK" || alloc[0].(map[string]any)["sharePct"] != "54.9" {
		t.Errorf("allocation = %v", alloc)
	}
	pnl := s["unrealizedPnl"].(map[string]any)
	if pnl["amount"].(map[string]any)["amountMinor"] != float64(127_625+185_000) {
		t.Errorf("pnl = %v", pnl)
	}
	if len(s["assets"].([]any)) != 3 {
		t.Errorf("assets = %v", s["assets"])
	}

	// The account part equals the grand total GET /accounts reports.
	gt := decode(t, u.call(e, http.MethodGet, "/accounts", ""))["grandTotal"].(map[string]any)["amountMinor"]
	if gt != s["accountsTotal"].(map[string]any)["amountMinor"] {
		t.Errorf("accounts part %v != GET /accounts grandTotal %v", s["accountsTotal"], gt)
	}

	d := decode(t, u.call(e, http.MethodGet, "/wealth/summary?displayCurrency=USD", ""))
	if d["displayCurrency"] != "USD" || d["netWorth"].(map[string]any)["currency"] != "USD" {
		t.Errorf("USD summary = %v", d)
	}
	wantProblem(t, u.call(e, http.MethodGet, "/wealth/summary?displayCurrency=EUR", ""), http.StatusBadRequest, "VALIDATION_FAILED")
}
