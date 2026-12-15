package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func envTransferBody(account, from, to string, amount int64) string {
	return fmt.Sprintf(`{"accountId":%q,"fromEnvelopeId":%q,"toEnvelopeId":%q,"amountMinor":%d,"occurredAt":%q}`,
		account, from, to, amount, occurredNow())
}

func acctTransferBody(from, to, extra string, amount int64) string {
	return fmt.Sprintf(`{"fromAccountId":%q,"toAccountId":%q,"amountMinor":%d,"occurredAt":%q%s}`,
		from, to, amount, occurredNow(), extra)
}

// freeFundsID is the system envelope, always the first row of the list.
func freeFundsID(t *testing.T, e *authEnv, u acctUser) string {
	t.Helper()
	return items(t, e, u)[0].(map[string]any)["id"].(string)
}

func TestTransfersHTTP_RequireAuthAndOnboarding(t *testing.T) {
	e := newAuthEnv(t, true)
	fresh := registerUser(t, e, "fresh@mail.com")
	id := uuid.NewString()
	bodies := map[string]string{
		"/transfers/envelope": envTransferBody(id, uuid.NewString(), uuid.NewString(), 1000),
		"/transfers/account":  acctTransferBody(id, uuid.NewString(), "", 1000),
	}
	for path, body := range bodies {
		wantProblem(t, send(e.r, http.MethodPost, "/api/v1"+path, body, "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
		wantProblem(t, fresh.call(e, http.MethodPost, path, body), http.StatusForbidden, "ONBOARDING_REQUIRED")
	}
}

// TC-API-015 through the full router.
func TestAccountTransferHTTP_US20(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	jago, bca := fundedWallet(t, e, u, 0), fundedWallet(t, e, u, 0)
	food, ff := newBudget(t, e, u, "Makan"), freeFundsID(t, e, u)
	if w := u.call(e, http.MethodPost, "/journals/income", journalBody(jago, "", 600_000)); w.Code != http.StatusCreated {
		t.Fatalf("income: %d %s", w.Code, w.Body)
	}
	if w := u.call(e, http.MethodPost, "/transfers/envelope", envTransferBody(jago, ff, food, 600_000)); w.Code != http.StatusCreated {
		t.Fatalf("envelope transfer: %d %s", w.Code, w.Body)
	}

	w := u.call(e, http.MethodPost, "/transfers/account", acctTransferBody(jago, bca, fmt.Sprintf(`,"fromEnvelopeId":%q`, food), 200_000))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	j := b["journal"].(map[string]any)
	bal := b["balances"].(map[string]any)
	if j["type"] != "ACCOUNT_TRANSFER" || len(j["postings"].([]any)) != 2 {
		t.Errorf("journal = %v", j)
	}
	if len(bal["accounts"].([]any)) != 2 || len(bal["cells"].([]any)) != 2 {
		t.Errorf("balances = %v", bal)
	}
	if ws, ok := b["warnings"].([]any); !ok || len(ws) != 0 {
		t.Errorf("warnings = %#v, want an empty list", b["warnings"])
	}
	for _, c := range bal["cells"].([]any) {
		m := c.(map[string]any)
		want := map[string]float64{jago: 400_000, bca: 200_000}[m["accountId"].(string)]
		if m["envelopeId"] != food || m["balanceMinor"] != want {
			t.Errorf("cell = %v, want %v in Makan", m, want)
		}
	}

	// Two tracking accounts have no cells; the arrays are still present.
	t1 := createWallet(t, e, u, `{"name":"Emas","type":"CASH","institutionName":"Cash","currency":"IDR","isBudgeted":false}`)["id"].(string)
	t2 := createWallet(t, e, u, `{"name":"Perak","type":"CASH","institutionName":"Cash","currency":"IDR","isBudgeted":false}`)["id"].(string)
	if w := u.call(e, http.MethodPost, "/journals/income", journalBody(t1, "", 5_000)); w.Code != http.StatusCreated {
		t.Fatalf("income: %d %s", w.Code, w.Body)
	}
	tb := decode(t, u.call(e, http.MethodPost, "/transfers/account", acctTransferBody(t1, t2, "", 2_000)))["balances"].(map[string]any)
	if cells, ok := tb["cells"].([]any); !ok || len(cells) != 0 {
		t.Errorf("cells = %#v, want an empty list", tb["cells"])
	}
	if accs, ok := tb["accounts"].([]any); !ok || len(accs) != 2 {
		t.Errorf("accounts = %#v", tb["accounts"])
	}
}

func TestEnvelopeTransferHTTP_Created(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	acc := fundedWallet(t, e, u, 100_000)
	food, ff := newBudget(t, e, u, "Makan"), freeFundsID(t, e, u)

	w := u.call(e, http.MethodPost, "/transfers/envelope", envTransferBody(acc, ff, food, 40_000))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	if b["journal"].(map[string]any)["type"] != "ENVELOPE_TRANSFER" {
		t.Errorf("journal = %v", b["journal"])
	}
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+acc, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(100_000) {
		t.Errorf("balance = %v, want unchanged", got)
	}
}

func TestTransfersHTTP_IdempotencyKey(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	from, to := fundedWallet(t, e, u, 100_000), fundedWallet(t, e, u, 0)
	body := acctTransferBody(from, to, "", 7_000)
	key := uuid.NewString()

	wantProblem(t, u.callWithoutKey(e, http.MethodPost, "/transfers/account", body), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")

	first := u.callWithKey(e, key, http.MethodPost, "/transfers/account", body)
	again := u.callWithKey(e, key, http.MethodPost, "/transfers/account", body)
	if first.Code != http.StatusCreated || again.Code != http.StatusCreated {
		t.Fatalf("replay: %d %s / %d %s", first.Code, first.Body, again.Code, again.Body)
	}
	if decode(t, first)["journal"].(map[string]any)["id"] != decode(t, again)["journal"].(map[string]any)["id"] {
		t.Errorf("replay made another journal: %s / %s", first.Body, again.Body)
	}
	if got := decode(t, u.call(e, http.MethodGet, "/accounts/"+to, ""))["balance"].(map[string]any)["amountMinor"]; got != float64(7_000) {
		t.Errorf("target balance = %v, want one transfer of 7000", got)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, "/transfers/account", acctTransferBody(from, to, "", 8_000)), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
}

func TestTransfersHTTP_ErrorCodes(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	other := onboardedUser(t, e, "b@mail.com")
	acc, acc2 := fundedWallet(t, e, u, 10_000), fundedWallet(t, e, u, 0)
	usd := createWallet(t, e, u, `{"name":"Dollar","type":"CASH","institutionName":"Cash","currency":"USD","isBudgeted":false}`)["id"].(string)
	foreign := fundedWallet(t, e, other, 10_000)
	food, ff := newBudget(t, e, u, "Makan"), freeFundsID(t, e, u)

	tests := []struct {
		name, path, body string
		status           int
		code             string
	}{
		{"same account", "/transfers/account", acctTransferBody(acc, acc, "", 100), 400, "SAME_SOURCE_AND_TARGET"},
		{"same envelope", "/transfers/envelope", envTransferBody(acc, food, food, 100), 400, "SAME_SOURCE_AND_TARGET"},
		{"IDR to USD", "/transfers/account", acctTransferBody(acc, usd, "", 100), 400, "CURRENCY_MISMATCH"},
		{"above the balance", "/transfers/account", acctTransferBody(acc, acc2, "", 10_001), 409, "INSUFFICIENT_FUNDS"},
		{"foreign account", "/transfers/account", acctTransferBody(acc, foreign, "", 100), 404, "NOT_FOUND"},
		{"foreign account, envelope transfer", "/transfers/envelope", envTransferBody(foreign, ff, food, 100), 404, "NOT_FOUND"},
		{"zero amount", "/transfers/account", acctTransferBody(acc, acc2, "", 0), 400, "VALIDATION_FAILED"},
		{"date too far ahead", "/transfers/account", fmt.Sprintf(`{"fromAccountId":%q,"toAccountId":%q,"amountMinor":1,"occurredAt":%q}`, acc, acc2, time.Now().Add(time.Hour).UTC().Format(time.RFC3339)), 400, "VALIDATION_FAILED"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			wantProblem(t, u.call(e, http.MethodPost, tt.path, tt.body), tt.status, tt.code)
		})
	}
}

// TC-API-024: a stored key is answered before the body is validated.
func TestTransfersHTTP_ReusedKeyWithAnInvalidBodyIs422(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	from, to := fundedWallet(t, e, u, 100_000), fundedWallet(t, e, u, 0)
	food, ff := newBudget(t, e, u, "Makan"), freeFundsID(t, e, u)
	cases := []struct {
		path, valid string
		invalid     []string
	}{
		{"/transfers/account", acctTransferBody(from, to, "", 1_000),
			[]string{acctTransferBody(from, to, "", 0), acctTransferBody(from, from, "", 1_000)}},
		{"/transfers/envelope", envTransferBody(from, ff, food, 1_000),
			[]string{envTransferBody(from, ff, food, 0), envTransferBody(from, ff, ff, 1_000)}},
	}
	for _, c := range cases {
		key := uuid.NewString()
		if w := u.callWithKey(e, key, http.MethodPost, c.path, c.valid); w.Code != http.StatusCreated {
			t.Fatalf("%s first: %d %s", c.path, w.Code, w.Body)
		}
		for _, body := range c.invalid {
			wantProblem(t, u.callWithKey(e, key, http.MethodPost, c.path, body), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")
		}
	}
}
