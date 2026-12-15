package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func occurredNow() string { return time.Now().UTC().Format(time.RFC3339) }

func journalBody(accountID, extra string, amount int64) string {
	return fmt.Sprintf(`{"accountId":%q,"amountMinor":%d,"occurredAt":%q%s}`, accountID, amount, occurredNow(), extra)
}

// fundedWallet creates a budgeted Wallet with an opening balance through the API.
func fundedWallet(t *testing.T, e *authEnv, u acctUser, opening int64) string {
	t.Helper()
	body := fmt.Sprintf(`{"name":%q,"type":"BANK","institutionName":"Bank Jago","currency":"IDR","isBudgeted":true,"openingBalanceMinor":%d}`,
		uuid.NewString(), opening)
	return createWallet(t, e, u, body)["id"].(string)
}

func newBudget(t *testing.T, e *authEnv, u acctUser, name string) string {
	t.Helper()
	w := u.call(e, http.MethodPost, "/envelopes", fmt.Sprintf(`{"name":%q,"kind":"NEEDS"}`, name))
	if w.Code != http.StatusCreated {
		t.Fatalf("create budget: %d %s", w.Code, w.Body)
	}
	return decode(t, w)["id"].(string)
}

func TestJournalsHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	body := journalBody(uuid.NewString(), "", 1000)
	fresh := registerUser(t, e, "fresh@mail.com")
	for _, path := range []string{"/journals/income", "/journals/expense"} {
		wantProblem(t, send(e.r, http.MethodPost, "/api/v1"+path, body, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		wantProblem(t, fresh.call(e, http.MethodPost, path, body), http.StatusForbidden, "ONBOARDING_REQUIRED")
	}
}

// TC-API-013 through the full router.
func TestExpenseHTTP_OverspentCellWarns(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc, food := fundedWallet(t, e, u, 1_000_000), ""
	food = newBudget(t, e, u, "Makan")

	w := u.call(e, http.MethodPost, "/journals/expense", journalBody(acc, fmt.Sprintf(`,"envelopeId":%q,"note":" kopi "`, food), 30_000))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	j := b["journal"].(map[string]any)
	p := j["postings"].([]any)[0].(map[string]any)
	if j["type"] != "EXPENSE" || j["note"] != "kopi" || p["amountMinor"] != float64(-30_000) || p["envelopeId"] != food || p["currency"] != "IDR" {
		t.Errorf("journal = %v", j)
	}
	bal := b["balances"].(map[string]any)
	if bal["account"].(map[string]any)["balanceMinor"] != float64(970_000) || bal["cell"].(map[string]any)["balanceMinor"] != float64(-30_000) {
		t.Errorf("balances = %v", bal)
	}
	if ws := b["warnings"].([]any); len(ws) != 1 || ws[0] != "CELL_OVERSPENT" {
		t.Errorf("warnings = %v", b["warnings"])
	}
}

func TestIncomeHTTP_Created(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 0)

	b := decode(t, u.call(e, http.MethodPost, "/journals/income", journalBody(acc, "", 250_000)))
	if b["journal"].(map[string]any)["type"] != "INCOME" || b["balances"].(map[string]any)["account"].(map[string]any)["balanceMinor"] != float64(250_000) {
		t.Errorf("body = %v", b)
	}
	if ws, ok := b["warnings"].([]any); !ok || len(ws) != 0 {
		t.Errorf("warnings = %#v, want an empty list", b["warnings"])
	}

	tracking := createWallet(t, e, u, `{"name":"Emas","type":"CASH","institutionName":"Cash","currency":"IDR","isBudgeted":false}`)["id"].(string)
	tb := decode(t, u.call(e, http.MethodPost, "/journals/income", journalBody(tracking, "", 1_000)))
	if _, has := tb["balances"].(map[string]any)["cell"]; has {
		t.Errorf("a tracking account has no cell: %v", tb["balances"])
	}
}

// Archived Pockets do not count (BR-48, INV-9).
func TestIncomeHTTP_WalletWhosePocketsAreArchived(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	wallet := fundedWallet(t, e, u, 0)
	w := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Saku","parentAccountId":%q}`, wallet))
	if w.Code != http.StatusCreated {
		t.Fatalf("pocket: %d %s", w.Code, w.Body)
	}
	if w := u.call(e, http.MethodPost, "/accounts/"+decode(t, w)["id"].(string)+"/archive", ""); w.Code != http.StatusNoContent {
		t.Fatalf("archive: %d %s", w.Code, w.Body)
	}

	if w := u.call(e, http.MethodPost, "/journals/income", journalBody(wallet, "", 3_000)); w.Code != http.StatusCreated {
		t.Fatalf("income: %d %s", w.Code, w.Body)
	}
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+wallet, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(3_000) {
		t.Errorf("balance = %v, want 3000", got)
	}
}

func TestJournalsHTTP_IdempotencyKey(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 0)
	body := journalBody(acc, "", 7_000)
	key := uuid.NewString()

	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/journals/income", body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")
	p := wantProblem(t, u.callWithKey(e, "not-a-uuid", http.MethodPost, "/journals/income", body), http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "Idempotency-Key", "INVALID")

	first := u.callWithKey(e, key, http.MethodPost, "/journals/income", body)
	again := u.callWithKey(e, key, http.MethodPost, "/journals/income", body)
	if first.Code != http.StatusCreated || again.Code != http.StatusCreated || first.Body.String() != again.Body.String() {
		t.Fatalf("replay: %d %s / %d %s", first.Code, first.Body, again.Code, again.Body)
	}
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+acc, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(7_000) {
		t.Errorf("balance = %v, want one posting of 7000", got)
	}
	// Whitespace and key order do not make it a different request; another amount does.
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/journals/income", journalBody(acc, "", 8_000)), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/journals/expense", body), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
}

// The all-zero UUID is the service's "no key"; accepting it would turn idempotency off.
func TestJournalsHTTP_NilIdempotencyKeyIsInvalid(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 10_000)

	p := wantProblem(t, u.callWithKey(e, uuid.Nil.String(), http.MethodPost, "/journals/expense", journalBody(acc, "", 1_000)),
		http.StatusBadRequest, "VALIDATION_FAILED")
	wantFieldError(t, p, "Idempotency-Key", "INVALID")
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+acc, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(10_000) {
		t.Errorf("balance = %v, want no expense posted", got)
	}
}

// TC-API-024: a stored key is answered before the body is validated.
func TestJournalsHTTP_ReusedKeyWithAnInvalidBodyIs422(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	key := uuid.NewString()

	if w := u.callWithKey(e, key, http.MethodPost, "/journals/expense", journalBody(acc, "", 1_000)); w.Code != http.StatusCreated {
		t.Fatalf("first: %d %s", w.Code, w.Body)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/journals/expense", journalBody(acc, "", 0)), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
}

func TestJournalsHTTP_ErrorCodes(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	other := onboardedUser(t, e, "b@mail.com")
	acc := fundedWallet(t, e, u, 10_000)
	tracking := createWallet(t, e, u, `{"name":"Emas","type":"CASH","institutionName":"Cash","currency":"IDR","isBudgeted":false}`)["id"].(string)
	foreign := fundedWallet(t, e, other, 10_000)
	archived := fundedWallet(t, e, u, 0)
	if w := u.call(e, http.MethodPost, "/accounts/"+archived+"/archive", ""); w.Code != http.StatusNoContent {
		t.Fatalf("archive: %d %s", w.Code, w.Body)
	}
	wallet := fundedWallet(t, e, u, 0)
	if w := u.call(e, http.MethodPost, "/accounts", fmt.Sprintf(`{"name":"Saku","parentAccountId":%q}`, wallet)); w.Code != http.StatusCreated {
		t.Fatalf("pocket: %d %s", w.Code, w.Body)
	}
	budget := newBudget(t, e, u, "Makan")
	envelope := func(id string) string { return fmt.Sprintf(`,"envelopeId":%q`, id) }

	tests := []struct {
		name, path, body string
		status           int
		code             string
	}{
		{"above the balance (TC-API-012)", "/journals/expense", journalBody(acc, "", 10_001), 409, "INSUFFICIENT_FUNDS"},
		{"envelope on a tracking account (TC-API-014)", "/journals/expense", journalBody(tracking, envelope(budget), 100), 400, "ENVELOPE_NOT_ALLOWED"},
		{"foreign account", "/journals/expense", journalBody(foreign, "", 100), 404, "NOT_FOUND"},
		{"unknown envelope", "/journals/expense", journalBody(acc, envelope(uuid.NewString()), 100), 404, "NOT_FOUND"},
		{"archived account", "/journals/income", journalBody(archived, "", 100), 409, "ARCHIVED"},
		{"wallet that has pockets", "/journals/income", journalBody(wallet, "", 100), 409, "ACCOUNT_HAS_POCKETS"},
		{"zero amount", "/journals/income", journalBody(acc, "", 0), 400, "VALIDATION_FAILED"},
		{"date too far ahead", "/journals/income", fmt.Sprintf(`{"accountId":%q,"amountMinor":1,"occurredAt":%q}`, acc, time.Now().Add(time.Hour).UTC().Format(time.RFC3339)), 400, "VALIDATION_FAILED"},
		{"missing date", "/journals/income", fmt.Sprintf(`{"accountId":%q,"amountMinor":1}`, acc), 400, "VALIDATION_FAILED"},
		{"not json", "/journals/income", `{`, 400, "VALIDATION_FAILED"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			wantProblem(t, u.call(e, http.MethodPost, tt.path, tt.body), tt.status, tt.code)
		})
	}
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+acc, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(10_000) {
		t.Errorf("a rejected request changed the balance to %v", got)
	}
}
