package httpapi_test

import (
	"fmt"
	"net/http"
	"testing"
	"time"

	"github.com/google/uuid"
)

func seedFxRate(t *testing.T, e *authEnv, daysAgo int, rate string) {
	t.Helper()
	date := time.Now().UTC().AddDate(0, 0, -daysAgo).Format(time.DateOnly)
	if _, err := e.pool.Exec(t.Context(),
		`INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',$1,$2::numeric,'frankfurter-ecb')`, date, rate); err != nil {
		t.Fatal(err)
	}
}

func usdWallet(t *testing.T, e *authEnv, u acctUser) string {
	t.Helper()
	body := fmt.Sprintf(`{"name":%q,"type":"BANK","institutionName":"Bybit","currency":"USD","isBudgeted":false}`, uuid.NewString())
	return createWallet(t, e, u, body)["id"].(string)
}

func fxBody(from, to string, out, in int64, extra string) string {
	return fmt.Sprintf(`{"fromAccountId":%q,"toAccountId":%q,"amountOutMinor":%d,"amountInMinor":%d,"occurredAt":%q%s}`,
		from, to, out, in, occurredNow(), extra)
}

func TestFxLatestHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "a@mail.com") // not onboarded: the rate needs a user, not setup
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/fx/latest", "", "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, u.call(e, http.MethodGet, "/fx/latest", ""), http.StatusServiceUnavailable, "FX_UNAVAILABLE")

	seedFxRate(t, e, 1, "18447.5")
	w := u.call(e, http.MethodGet, "/fx/latest", "")
	if w.Code != http.StatusOK {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	if b["base"] != "USD" || b["quote"] != "IDR" || b["rate"] != "18447.5" || b["source"] != "frankfurter-ecb" || b["stale"] != false {
		t.Errorf("body = %v", b)
	}
	if _, err := time.Parse(time.DateOnly, b["rateDate"].(string)); err != nil {
		t.Errorf("rateDate = %v", b["rateDate"])
	}
	if _, err := time.Parse(time.RFC3339, b["fetchedAt"].(string)); err != nil {
		t.Errorf("fetchedAt = %v", b["fetchedAt"])
	}
}

func TestFxLatestHTTP_StaleAfterFourDays(t *testing.T) {
	e := newAuthEnv(t, true)
	u := registerUser(t, e, "a@mail.com")
	seedFxRate(t, e, 6, "18000")
	if got := decode(t, u.call(e, http.MethodGet, "/fx/latest", ""))["stale"]; got != true {
		t.Errorf("stale = %v, want true for a 6 day old rate", got)
	}
}

func TestFxTransferHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	u, other := onboardedUser(t, e, "a@mail.com"), onboardedUser(t, e, "b@mail.com")
	idr, usd := fundedWallet(t, e, u, 2_000_000), usdWallet(t, e, u)
	idr2, foreign := fundedWallet(t, e, u, 0), usdWallet(t, e, other)
	seedFxRate(t, e, 1, "18412")
	path := "/transfers/fx"

	wantProblem(t, send(e.r, http.MethodPost, "/api/v1"+path, fxBody(idr, usd, 1, 1, ""), "X-Client", "android"), http.StatusUnauthorized, "UNAUTHENTICATED")
	wantProblem(t, u.callWithoutKey(e, http.MethodPost, path, fxBody(idr, usd, 1_850_000, 10_000, "")), http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED")

	key := uuid.NewString()
	w := u.callWithKey(e, key, http.MethodPost, path, fxBody(idr, usd, 1_850_000, 10_000, `,"note":"Top up Bybit"`))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	j := b["journal"].(map[string]any)
	if j["type"] != "FX_TRANSFER" || j["fxRate"] != "18500" || b["referenceRate"] != "18412" {
		t.Errorf("journal = %v reference = %v", j, b["referenceRate"])
	}
	posts := j["postings"].([]any)
	if len(posts) != 2 || posts[0].(map[string]any)["amountMinor"] != float64(-1_850_000) || posts[1].(map[string]any)["currency"] != "USD" {
		t.Errorf("postings = %v", posts)
	}
	if ws, ok := b["warnings"].([]any); !ok || len(ws) != 0 {
		t.Errorf("warnings = %#v", b["warnings"])
	}
	if got := len(b["balances"].(map[string]any)["accounts"].([]any)); got != 2 {
		t.Errorf("accounts = %d", got)
	}

	// The same key replays the first answer and posts once.
	again := u.callWithKey(e, key, http.MethodPost, path, fxBody(idr, usd, 1_850_000, 10_000, `,"note":"Top up Bybit"`))
	if again.Code != http.StatusCreated || decode(t, again)["journal"].(map[string]any)["id"] != j["id"] {
		t.Errorf("replay = %d %s", again.Code, again.Body)
	}
	wantProblem(t, u.callWithKey(e, key, http.MethodPost, path, fxBody(idr, usd, 1, 1, "")), http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED")

	// The journal detail carries the rate.
	if got := getJournal(t, e, u, j["id"].(string))["fxRate"]; got != "18500" {
		t.Errorf("detail fxRate = %v", got)
	}

	wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, idr2, 100, 100, "")), http.StatusBadRequest, "SAME_CURRENCY")
	wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, idr, 100, 100, "")), http.StatusBadRequest, "SAME_SOURCE_AND_TARGET")
	wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, foreign, 100, 1, "")), http.StatusNotFound, "NOT_FOUND")
	wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, usd, 999_999_999, 5_000_000, "")), http.StatusConflict, "INSUFFICIENT_FUNDS")
	wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, usd, 1, 1, fmt.Sprintf(`,"toEnvelopeId":%q`, uuid.NewString()))), http.StatusBadRequest, "ENVELOPE_NOT_ALLOWED")
	wantFieldError(t, wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, usd, 1_850_000, 1_000_000_000_000, "")), http.StatusBadRequest, "VALIDATION_FAILED"), "amountInMinor", "INVALID")
	// A rate numeric(20,10) cannot hold is refused before it reaches the database.
	wantFieldError(t, wantProblem(t, u.call(e, http.MethodPost, path, fxBody(idr, usd, 999_999_999, 1, "")), http.StatusBadRequest, "VALIDATION_FAILED"), "amountInMinor", "INVALID")
}

func TestFxTransferHTTP_DeviationWarning(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	idr, usd := fundedWallet(t, e, u, 2_000_000), usdWallet(t, e, u)
	seedFxRate(t, e, 0, "18500")

	// 1,850,000 IDR for $94.34 is about 19,610 per USD: 6% above the reference.
	w := u.call(e, http.MethodPost, "/transfers/fx", fxBody(idr, usd, 1_850_000, 9_434, ""))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	ws, _ := decode(t, w)["warnings"].([]any)
	if len(ws) != 1 || ws[0] != "FX_RATE_DEVIATION" {
		t.Errorf("warnings = %v", ws)
	}
}

func TestFxTransferHTTP_WithoutAReferenceRateThereIsNoWarning(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	idr, usd := fundedWallet(t, e, u, 2_000_000), usdWallet(t, e, u)
	w := u.call(e, http.MethodPost, "/transfers/fx", fxBody(idr, usd, 1_850_000, 1, ""))
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	b := decode(t, w)
	if ws, _ := b["warnings"].([]any); len(ws) != 0 || b["referenceRate"] != nil {
		t.Errorf("warnings = %v reference = %v", ws, b["referenceRate"])
	}
}

func TestAmendHTTP_FxTransfer(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	idr, usd := fundedWallet(t, e, u, 2_000_000), usdWallet(t, e, u)
	id := postJournal(t, e, u, "/transfers/fx", fxBody(idr, usd, 1_850_000, 10_000, ""))
	path := "/journals/" + id + "/amend"

	body := fmt.Sprintf(`{"fromAccountId":%q,"toAccountId":%q,"amountMinor":1900000,"amountInMinor":10000,"occurredAt":%q}`, idr, usd, occurredNow())
	w := u.call(e, http.MethodPost, path, body)
	if w.Code != http.StatusCreated {
		t.Fatalf("status = %d: %s", w.Code, w.Body)
	}
	if j := decode(t, w)["journal"].(map[string]any); j["type"] != "FX_TRANSFER" || j["fxRate"] != "19000" {
		t.Errorf("journal = %v", j)
	}
}

func TestAccountsHTTP_GrandTotal(t *testing.T) {
	e := newAuthEnv(t, true)
	u := onboardedUser(t, e, "a@mail.com")
	fundedWallet(t, e, u, 1_000_000)
	usd := usdWallet(t, e, u)
	if _, err := e.pool.Exec(t.Context(), `UPDATE accounts SET balance_minor = 1234 WHERE id = $1`, usd); err != nil {
		t.Fatal(err)
	}

	// No rate yet: the conversion is refused, the rest of the list stays.
	b := decode(t, u.call(e, http.MethodGet, "/accounts", ""))
	if v, ok := b["grandTotal"]; !ok || v != nil {
		t.Errorf("grandTotal = %v, want null", v)
	}
	if v, ok := b["fx"]; !ok || v != nil {
		t.Errorf("fx = %v, want null", v)
	}
	if len(b["totals"].([]any)) != 2 {
		t.Errorf("totals = %v", b["totals"])
	}

	seedFxRate(t, e, 1, "18500")
	b = decode(t, u.call(e, http.MethodGet, "/accounts", ""))
	gt := b["grandTotal"].(map[string]any)
	if gt["amountMinor"] != float64(1_228_290) || gt["currency"] != "IDR" {
		t.Errorf("grandTotal = %v", gt)
	}
	f := b["fx"].(map[string]any)
	if f["rate"] != "18500" || f["stale"] != false || f["rateDate"] == "" {
		t.Errorf("fx = %v", f)
	}
}
