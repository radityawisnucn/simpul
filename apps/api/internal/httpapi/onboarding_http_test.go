package httpapi_test

import (
	"context"
	"fmt"
	"net/http"
	"os"
	"slices"
	"strings"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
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

// completeBody is the spec 09 example.
const completeBody = `{
  "profile": {"locale": "id", "baseCurrency": "IDR", "timezone": "Asia/Jakarta",
              "incomeFrequency": "MONTHLY", "incomeAnchor": "2026-12-25"},
  "accounts": [
    {"clientRef": "a1", "institutionCode": "jago", "institutionName": "Bank Jago", "type": "BANK",
     "name": "Jago", "currency": "IDR", "isBudgeted": true, "openingBalanceMinor": 0},
    {"clientRef": "a1p", "parentRef": "a1", "name": "Utama", "openingBalanceMinor": 3000000},
    {"clientRef": "a2", "institutionCode": "bybit", "institutionName": "Bybit", "type": "EWALLET",
     "name": "Spot", "currency": "USD", "isBudgeted": false, "openingBalanceMinor": 25000}],
  "envelopes": [
    {"clientRef": "e1", "name": "Makan", "kind": "NEEDS", "icon": "fork", "budgetPeriod": "DAILY", "budgetLimitMinor": 50000},
    {"clientRef": "e2", "name": "Dana Darurat", "kind": "SAVINGS", "icon": "shield", "targetMinor": 6000000, "targetDate": "2027-06-30"}],
  "allocations": [
    {"accountRef": "a1p", "envelopeRef": "e1", "amountMinor": 1000000},
    {"accountRef": "a1p", "envelopeRef": "e2", "amountMinor": 1500000}],
  "assets": [],
  "recurringItems": []
}`

// setupState is what a complete may leave behind: accounts, Budgets (Free Funds excluded), journals, the flag.
type setupState struct {
	accounts, envelopes, journals int
	onboarded                     bool
}

func stateOf(t *testing.T, e *authEnv, u acctUser) setupState {
	t.Helper()
	var s setupState
	err := e.pool.QueryRow(context.Background(), `SELECT
		(SELECT count(*) FROM accounts WHERE user_id = $1),
		(SELECT count(*) FROM envelopes WHERE user_id = $1 AND NOT is_system),
		(SELECT count(*) FROM journal_entries WHERE user_id = $1),
		(SELECT is_onboarded FROM users WHERE id = $1)`, u.id).Scan(&s.accounts, &s.envelopes, &s.journals, &s.onboarded)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func reconcileClean(t *testing.T, e *authEnv) {
	t.Helper()
	broken, err := ledger.Reconcile(context.Background(), e.pool)
	if err != nil || len(broken) > 0 {
		t.Fatalf("reconcile: %v %v", broken, err)
	}
}

// TC-API-014 (FR-ONB-09, FR-ONB-10): the whole setup lands in one request, and only once.
func TestCompleteHTTP_SpecExample(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/onboarding/complete", completeBody, "X-Client", "android", "Idempotency-Key", uuid.NewString()),
		http.StatusUnauthorized, "UNAUTHENTICATED")

	u := registerUser(t, e, "setup@mail.com")
	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", completeBody)
	if w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	first := w.Body.String()
	b := decode(t, w)
	if b["isOnboarded"] != true {
		t.Errorf("isOnboarded = %v", b["isOnboarded"])
	}
	ids := map[string]string{}
	for _, list := range []string{"accounts", "envelopes"} {
		for _, it := range b[list].([]any) {
			m := it.(map[string]any)
			ids[m["clientRef"].(string)] = m["id"].(string)
		}
	}
	for _, ref := range []string{"a1", "a1p", "a2", "e1", "e2"} {
		if _, err := uuid.Parse(ids[ref]); err != nil {
			t.Errorf("ref %s has no id: %v", ref, b)
		}
	}
	if got := b["accounts"].([]any)[1].(map[string]any)["clientRef"]; got != "a1p" {
		t.Errorf("accounts are not in request order: %v", b["accounts"])
	}

	me := decode(t, u.call(e, http.MethodGet, "/auth/me", ""))
	if me["isOnboarded"] != true || me["incomeFrequency"] != "MONTHLY" || me["incomeAnchor"] != "2026-12-25" || me["baseCurrency"] != "IDR" {
		t.Errorf("me = %v", me)
	}

	money := func(a map[string]any) float64 { return a["balance"].(map[string]any)["amountMinor"].(float64) }
	jago := decode(t, u.call(e, http.MethodGet, "/accounts/"+ids["a1"], ""))
	pockets, _ := jago["pockets"].([]any)
	if money(jago) != 3_000_000 || len(pockets) != 1 || pockets[0].(map[string]any)["id"] != ids["a1p"] {
		t.Errorf("Jago = %v", jago)
	}
	if spot := decode(t, u.call(e, http.MethodGet, "/accounts/"+ids["a2"], "")); money(spot) != 25_000 || spot["isBudgeted"] != false {
		t.Errorf("Spot = %v", spot)
	}
	if w := u.call(e, http.MethodGet, "/accounts", ""); w.Code != http.StatusOK || len(decode(t, w)["groups"].([]any)) != 2 {
		t.Errorf("accounts list: %d %s", w.Code, w.Body)
	}

	totals := map[string]float64{}
	for _, it := range decode(t, u.call(e, http.MethodGet, "/envelopes", ""))["items"].([]any) {
		m := it.(map[string]any)
		totals[m["name"].(string)] = m["total"].(map[string]any)["amountMinor"].(float64)
	}
	if totals["Makan"] != 1_000_000 || totals["Dana Darurat"] != 1_500_000 || len(totals) != 3 {
		t.Errorf("envelope totals = %v", totals)
	}

	var opening, allocation int
	if err := e.pool.QueryRow(context.Background(), `SELECT
		count(*) FILTER (WHERE type = 'OPENING_BALANCE'), count(*) FILTER (WHERE type = 'ALLOCATION')
		FROM journal_entries WHERE user_id = $1`, u.id).Scan(&opening, &allocation); err != nil {
		t.Fatal(err)
	}
	if opening != 2 || allocation != 1 {
		t.Errorf("journals: %d opening, %d allocation; want 2 and 1", opening, allocation)
	}
	reconcileClean(t, e)

	// Review Focus 1: a retry replays, a second setup is refused, and neither writes anything.
	before := stateOf(t, e, u)
	w = u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", completeBody)
	if w.Code != http.StatusCreated || w.Body.String() != first {
		t.Errorf("replay: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/onboarding/complete", completeBody), http.StatusConflict, "ONBOARDING_ALREADY_COMPLETED")
	if after := stateOf(t, e, u); after != before {
		t.Errorf("state changed from %+v to %+v", before, after)
	}
}

// ADR-0034: the skin picked during setup is the Wallet's from the start.
func TestCompleteHTTP_CardDesign(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "skin@mail.com")
	w := u.call(e, http.MethodPost, "/onboarding/complete", setupBody(
		`{"clientRef":"w","type":"BANK","institutionCode":"bca","institutionName":"BCA","name":"Utama","currency":"IDR","isBudgeted":true,"cardDesign":"bca-kk-visa-black"}`, "", ""))
	if w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	id := decode(t, w)["accounts"].([]any)[0].(map[string]any)["id"].(string)
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+id, ""))["cardDesign"]; got != "bca-kk-visa-black" {
		t.Errorf("cardDesign = %v", got)
	}
}

func TestCompleteHTTP_IdempotencyKey(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "setup@mail.com")
	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/onboarding/complete", completeBody), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	p := wantProblem(t, u.callWithKey(e, uuid.Nil.String(), http.MethodPost, "/onboarding/complete", completeBody), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "Idempotency-Key", "INVALID")

	key := uuid.NewString()
	if w := u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", completeBody); w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	other := strings.Replace(completeBody, `"Makan"`, `"Jajan"`, 1)
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", other), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")

	// A stored key is answered before the body is validated: an invalid body under it is not 400.
	invalid := strings.Replace(completeBody, `"openingBalanceMinor": 0`, `"openingBalanceMinor": 5`, 1)
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", invalid), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
}

// D-75 item 5: an omitted timezone keeps the stored one, a sent one replaces it.
func TestCompleteHTTP_Timezone(t *testing.T) {
	e := newAuthEnv(t, true)
	wallet := wallets(1)
	tz := func(u acctUser) any { return decode(t, u.call(e, http.MethodGet, "/auth/me", ""))["timezone"] }

	byDefault := registerUser(t, e, "default@mail.com")
	if w := byDefault.call(e, http.MethodPost, "/onboarding/complete", setupBody(wallet, "", "")); w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	if got := tz(byDefault); got != "Asia/Jakarta" {
		t.Errorf("omitted timezone: %v, want the default Asia/Jakarta", got)
	}

	patched := registerUser(t, e, "patched@mail.com")
	if w := patched.call(e, http.MethodPatch, "/me", `{"timezone":"Asia/Makassar"}`); w.Code != http.StatusOK {
		t.Fatalf("patch: %d %s", w.Code, w.Body)
	}
	if w := patched.call(e, http.MethodPost, "/onboarding/complete", setupBody(wallet, "", "")); w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	if got := tz(patched); got != "Asia/Makassar" {
		t.Errorf("omitted timezone: %v, want the stored Asia/Makassar", got)
	}

	sent := registerUser(t, e, "sent@mail.com")
	body := strings.Replace(setupBody(wallet, "", ""), `"locale"`, `"timezone":"Asia/Jayapura","locale"`, 1)
	if w := sent.call(e, http.MethodPost, "/onboarding/complete", body); w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	if got := tz(sent); got != "Asia/Jayapura" {
		t.Errorf("sent timezone: %v, want Asia/Jayapura", got)
	}
}

// The Dart builder's body (apps/mobile/test/setup/onboarding_request_test.dart
// expects the same file), posted as it is: either side changing the shape breaks a test.
func TestCompleteHTTP_SharedFixture(t *testing.T) {
	raw, err := os.ReadFile("../../../../packages/contract/fixtures/onboarding_complete.json")
	if err != nil {
		t.Fatal(err)
	}
	body := string(raw)
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "fixture@mail.com")
	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", body)
	if w.Code != http.StatusCreated {
		t.Fatalf("complete: %d %s", w.Code, w.Body)
	}
	first := w.Body.String()

	var names []string
	for _, g := range decode(t, u.call(e, http.MethodGet, "/accounts", ""))["groups"].([]any) {
		for _, it := range g.(map[string]any)["accounts"].([]any) {
			a := it.(map[string]any)
			names = append(names, a["name"].(string))
			pockets, _ := a["pockets"].([]any)
			for _, p := range pockets {
				names = append(names, a["name"].(string)+"/"+p.(map[string]any)["name"].(string))
			}
		}
	}
	slices.Sort(names)
	if want := []string{"Dolar", "Dompet", "Utama", "Utama/Harian", "Utama/Tabungan"}; !slices.Equal(names, want) {
		t.Errorf("accounts = %v, want %v", names, want)
	}

	totals := map[string]float64{}
	for _, it := range decode(t, u.call(e, http.MethodGet, "/envelopes", ""))["items"].([]any) {
		m := it.(map[string]any)
		totals[m["name"].(string)] = m["total"].(map[string]any)["amountMinor"].(float64)
	}
	if totals["Makan"] != 800_000 || totals["Internet"] != 395_000 || totals["Dana Darurat"] != 600_000 || len(totals) != 4 {
		t.Errorf("envelope totals = %v", totals)
	}
	reconcileClean(t, e)

	before := stateOf(t, e, u)
	w = u.callWithKey(e, key, http.MethodPost, "/onboarding/complete", body)
	if w.Code != http.StatusCreated || w.Body.String() != first {
		t.Errorf("replay: %d %s", w.Code, w.Body)
	}
	if after := stateOf(t, e, u); after != before {
		t.Errorf("replay changed the state from %+v to %+v", before, after)
	}
}

// wallets returns n budgeted IDR Wallet entries w0..w(n-1).
func wallets(n int) string {
	parts := make([]string, n)
	for i := range parts {
		parts[i] = fmt.Sprintf(`{"clientRef":"w%d","type":"CASH","institutionName":"Tunai","name":"Dompet %d","currency":"IDR","isBudgeted":true}`, i, i)
	}
	return strings.Join(parts, ",")
}

func budgets(n int) string {
	parts := make([]string, n)
	for i := range parts {
		parts[i] = fmt.Sprintf(`{"clientRef":"e%d","name":"Budget %d","kind":"WANTS"}`, i, i)
	}
	return strings.Join(parts, ",")
}

func setupBody(accounts, envelopes, allocations string) string {
	return `{"profile":{"locale":"en","baseCurrency":"IDR","incomeFrequency":"DAILY"},` +
		`"accounts":[` + accounts + `],"envelopes":[` + envelopes + `],"allocations":[` + allocations + `],"assets":[],"recurringItems":[]}`
}

// Review Focus 2 and 3: every failure, early or midway, answers the right problem and saves nothing.
func TestCompleteHTTP_FailuresSaveNothing(t *testing.T) {
	e := newAuthEnv(t, true)
	const (
		wallet  = `{"clientRef":"w","type":"BANK","institutionCode":"jago","institutionName":"Bank Jago","name":"Jago","currency":"IDR","isBudgeted":true,"openingBalanceMinor":100}`
		pocket  = `{"clientRef":"p","parentRef":"w","name":"Harian","openingBalanceMinor":100}`
		pocket2 = `{"clientRef":"p2","parentRef":"p","name":"Kedua"}`
		track   = `{"clientRef":"t","type":"EWALLET","institutionCode":"bybit","institutionName":"Bybit","name":"Spot","currency":"USD","isBudgeted":false,"openingBalanceMinor":5}`
		env     = `{"clientRef":"e","name":"Makan","kind":"NEEDS"}`
	)
	cases := []struct {
		name, body  string
		status      int
		code, field string
		fieldCode   string
	}{
		{"41 accounts", setupBody(wallets(41), "", ""), http.StatusConflict, "LIMIT_REACHED", "", ""},
		{"31 budgets", setupBody(wallets(1), budgets(31), ""), http.StatusConflict, "LIMIT_REACHED", "", ""},
		{"duplicate Wallet name", setupBody(wallet+`,`+strings.Replace(wallet, `"clientRef":"w"`, `"clientRef":"w2"`, 1), "", ""),
			http.StatusConflict, "NAME_TAKEN", "", ""},
		{"bad card design", setupBody(strings.Replace(wallet, `"clientRef":"w"`, `"clientRef":"w","cardDesign":"../Logo.png"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[0].cardDesign", "INVALID"},
		{"card design on a Pocket", setupBody(strings.Replace(wallet, `100}`, `0}`, 1)+`,`+strings.Replace(pocket, `"name"`, `"cardDesign":"plain","name"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[1].cardDesign", "NOT_ALLOWED"},
		{"over-allocation", setupBody(strings.Replace(wallet, `100}`, `0}`, 1)+`,`+pocket, env, `{"accountRef":"p","envelopeRef":"e","amountMinor":101}`),
			http.StatusConflict, "INSUFFICIENT_FUNDS", "", ""},
		{"budgeted Wallet in another currency", setupBody(strings.Replace(wallet, `"IDR"`, `"USD"`, 1), "", ""),
			http.StatusBadRequest, "CURRENCY_MISMATCH", "", ""},
		{"unknown institution", setupBody(strings.Replace(wallet, `"jago"`, `"nope"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[0].institutionCode", "UNKNOWN"},
		{"unknown parentRef", setupBody(wallet+`,`+strings.Replace(pocket, `"parentRef":"w"`, `"parentRef":"x"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[1].parentRef", "UNKNOWN"},
		{"later parentRef", setupBody(pocket+`,`+wallet, "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[0].parentRef", "UNKNOWN"},
		{"parentRef to a Pocket", setupBody(wallet+`,`+pocket+`,`+pocket2, "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[2].parentRef", "NOT_A_WALLET"},
		{"Pocket with Wallet fields", setupBody(wallet+`,`+strings.Replace(pocket, `"name"`, `"currency":"IDR","name"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[1].currency", "NOT_ALLOWED"},
		{"Wallet with Pockets and an opening balance", setupBody(wallet+`,`+pocket, "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[0].openingBalanceMinor", "NOT_ALLOWED"},
		{"duplicate account clientRef", setupBody(wallet+`,`+strings.Replace(track, `"clientRef":"t"`, `"clientRef":"w"`, 1), "", ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "accounts[1].clientRef", "DUPLICATE"},
		{"duplicate envelope clientRef", setupBody(wallets(1), env+`,`+strings.Replace(env, "Makan", "Jajan", 1), ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "envelopes[1].clientRef", "DUPLICATE"},
		{"bad envelope", setupBody(wallets(1), `{"clientRef":"e","name":"Makan","kind":"NEEDS","budgetPeriod":"DAILY"}`, ""),
			http.StatusBadRequest, "VALIDATION_FAILED", "envelopes[0].budgetLimitMinor", "REQUIRED"},
		{"allocation to a Wallet with Pockets", setupBody(strings.Replace(wallet, `100}`, `0}`, 1)+`,`+pocket, env, `{"accountRef":"w","envelopeRef":"e","amountMinor":1}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[0].accountRef", "HAS_POCKETS"},
		{"allocation to an unknown account", setupBody(wallet, env, `{"accountRef":"x","envelopeRef":"e","amountMinor":1}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[0].accountRef", "UNKNOWN"},
		{"allocation to an unknown Budget", setupBody(wallet, env, `{"accountRef":"w","envelopeRef":"x","amountMinor":1}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[0].envelopeRef", "UNKNOWN"},
		{"allocation to a tracking Wallet", setupBody(track, env, `{"accountRef":"t","envelopeRef":"e","amountMinor":1}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[0].accountRef", "NOT_BUDGETED"},
		{"allocation sent twice", setupBody(wallet, env, `{"accountRef":"w","envelopeRef":"e","amountMinor":1},{"accountRef":"w","envelopeRef":"e","amountMinor":2}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[1].envelopeRef", "DUPLICATE"},
		{"allocation of zero", setupBody(wallet, env, `{"accountRef":"w","envelopeRef":"e","amountMinor":0}`),
			http.StatusBadRequest, "VALIDATION_FAILED", "allocations[0].amountMinor", "INVALID"},
		{"no accounts", setupBody("", "", ""), http.StatusBadRequest, "VALIDATION_FAILED", "accounts", "REQUIRED"},
		{"recurring items", strings.Replace(setupBody(wallet, "", ""), `"recurringItems":[]`, `"recurringItems":[{"name":"Listrik","accountRef":"nope","envelopeRef":"nope","amountMinor":1,"dueDay":5}]`, 1),
			http.StatusBadRequest, "VALIDATION_FAILED", "recurringItems[0].accountRef", "UNKNOWN"},
		{"assets", strings.Replace(setupBody(wallet, "", ""), `"assets":[]`, `"assets":[{"name":"Emas"}]`, 1),
			http.StatusBadRequest, "VALIDATION_FAILED", "assets", "NOT_ALLOWED"},
		{"monthly income without anchor", strings.Replace(setupBody(wallet, "", ""), `"DAILY"`, `"MONTHLY"`, 1),
			http.StatusBadRequest, "VALIDATION_FAILED", "profile.incomeAnchor", "REQUIRED"},
		{"bad timezone", strings.Replace(setupBody(wallet, "", ""), `"locale"`, `"timezone":"Mars/Base","locale"`, 1),
			http.StatusBadRequest, "VALIDATION_FAILED", "profile.timezone", "INVALID"},
	}
	for i, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			u := registerUser(t, e, fmt.Sprintf("f%d@mail.com", i))
			p := wantProblem(t, u.call(e, http.MethodPost, "/onboarding/complete", c.body), c.status, c.code)
			if c.field != "" {
				wantFieldError(t, p, c.field, c.fieldCode)
			}
			if s := stateOf(t, e, u); s != (setupState{}) {
				t.Errorf("saved %+v", s)
			}
		})
	}
	reconcileClean(t, e)
}

// BR-41: a demo user who starts empty completes like anyone else, capped at 20 accounts and 15 Budgets.
func TestCompleteHTTP_DemoUser(t *testing.T) {
	e := newAuthEnv(t, true)
	demoUser := func() acctUser {
		w := send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android")
		if w.Code != http.StatusCreated {
			t.Fatalf("demo: %d %s", w.Code, w.Body)
		}
		b := decode(t, w)
		return acctUser{id: uuid.MustParse(b["user"].(map[string]any)["id"].(string)), token: b["accessToken"].(string)}
	}
	over := demoUser()
	wantProblem(t, over.call(e, http.MethodPost, "/onboarding/complete", setupBody(wallets(21), "", "")), http.StatusConflict, "LIMIT_REACHED")
	if s := stateOf(t, e, over); s != (setupState{}) {
		t.Errorf("saved %+v", s)
	}
	overBudgets := demoUser()
	wantProblem(t, overBudgets.call(e, http.MethodPost, "/onboarding/complete", setupBody(wallets(1), budgets(16), "")), http.StatusConflict, "LIMIT_REACHED")
	if s := stateOf(t, e, overBudgets); s != (setupState{}) {
		t.Errorf("saved %+v", s)
	}
	ok := demoUser()
	if w := ok.call(e, http.MethodPost, "/onboarding/complete", setupBody(wallets(20), budgets(15), "")); w.Code != http.StatusCreated {
		t.Fatalf("demo complete: %d %s", w.Code, w.Body)
	}
	if s := stateOf(t, e, ok); s != (setupState{accounts: 20, envelopes: 15, onboarded: true}) {
		t.Errorf("state = %+v", s)
	}
}

// demoUser starts a demo workspace through the API.
func demoUser(t *testing.T, e *authEnv) acctUser {
	t.Helper()
	w := send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android")
	if w.Code != http.StatusCreated {
		t.Fatalf("demo: %d %s", w.Code, w.Body)
	}
	return acctUser{token: decode(t, w)["accessToken"].(string)}
}

// FR-ONB-14: a demo user takes the sample data once, the answer replays, and the data is readable.
func TestSampleHTTP_DemoUser(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/onboarding/sample", "", "X-Client", "android", "Idempotency-Key", uuid.NewString()),
		http.StatusUnauthorized, "UNAUTHENTICATED")

	u := demoUser(t, e)
	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/onboarding/sample", ""), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")

	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, "/onboarding/sample", "")
	if w.Code != http.StatusCreated {
		t.Fatalf("sample: %d %s", w.Code, w.Body)
	}
	first := w.Body.String()
	b := decode(t, w)
	if b["isOnboarded"] != true || len(b["accounts"].([]any)) != 6 || len(b["envelopes"].([]any)) != 11 {
		t.Fatalf("result = %v", b)
	}
	if w = u.callWithKey(e, key, http.MethodPost, "/onboarding/sample", ""); w.Code != http.StatusCreated || w.Body.String() != first {
		t.Errorf("replay: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.call(e, http.MethodPost, "/onboarding/sample", ""), http.StatusConflict, "ONBOARDING_ALREADY_COMPLETED")

	// Onboarded now: the money endpoints answer, and the sample is in the ledger.
	if w = u.call(e, http.MethodGet, "/accounts", ""); w.Code != http.StatusOK {
		t.Fatalf("accounts: %d %s", w.Code, w.Body)
	}
	w = u.call(e, http.MethodGet, "/journals", "")
	if w.Code != http.StatusOK || len(decode(t, w)["items"].([]any)) < 5 {
		t.Fatalf("journals: %d %s", w.Code, w.Body)
	}
}

func TestSampleHTTP_RegisteredUserRefused(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "sample@mail.com")
	wantProblem(t, u.call(e, http.MethodPost, "/onboarding/sample", ""), http.StatusForbidden, "DEMO_ONLY")
}
