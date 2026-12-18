package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func newUSDAccount(t *testing.T, pool *pgxpool.Pool, user uuid.UUID) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, $2, 'BANK', 'Bybit', 'USD', false) RETURNING id`, user, uuid.NewString())
}

func seedRate(t *testing.T, pool *pgxpool.Pool, date, rate string) {
	t.Helper()
	if _, err := pool.Exec(context.Background(),
		`INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',$1,$2::numeric,'test')`, date, rate); err != nil {
		t.Fatal(err)
	}
}

func fxIn(from, to uuid.UUID, out, in int64) ledger.FxTransferInput {
	return ledger.FxTransferInput{FromAccountID: from, ToAccountID: to, AmountOutMinor: out, AmountInMinor: in, OccurredAt: now}
}

func fxRateOf(t *testing.T, pool *pgxpool.Pool, journal uuid.UUID) string {
	t.Helper()
	return mustScan[string](t, pool, `SELECT fx_rate::text FROM journal_entries WHERE id = $1`, journal)
}

func TestFxTransfer_IDRToUSD(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	ff := freeFunds(t, pool, user)
	seedRate(t, pool, "2026-12-14", "18412")
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_850_000, 10_000))
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "FX_TRANSFER" {
		t.Errorf("type = %s", res.Journal.Type)
	}
	want := []ledger.Posting{
		{AccountID: idr, EnvelopeID: &ff, AmountMinor: -1_850_000, Currency: "IDR"},
		{AccountID: usd, AmountMinor: 10_000, Currency: "USD"},
	}
	if !reflect.DeepEqual(res.Journal.Postings, want) {
		t.Errorf("postings = %+v, want %+v", res.Journal.Postings, want)
	}
	if res.Journal.FxRate == nil || *res.Journal.FxRate != "18500" {
		t.Errorf("journal fx rate = %v, want 18500", res.Journal.FxRate)
	}
	if res.ReferenceRate == nil || *res.ReferenceRate != "18412" {
		t.Errorf("reference rate = %v, want 18412", res.ReferenceRate)
	}
	if len(res.Warnings) != 0 || res.Warnings == nil {
		t.Errorf("warnings = %#v, want an empty list", res.Warnings)
	}
	wantBalances := []ledger.AccountBalance{{ID: idr, BalanceMinor: 150_000}, {ID: usd, BalanceMinor: 10_000}}
	if len(res.Accounts) != 2 {
		t.Fatalf("accounts = %+v", res.Accounts)
	}
	for _, b := range wantBalances {
		if balance(t, pool, b.ID) != b.BalanceMinor {
			t.Errorf("balance of %s = %d, want %d", b.ID, balance(t, pool, b.ID), b.BalanceMinor)
		}
	}
	if cell(t, pool, idr, ff) != 150_000 {
		t.Errorf("free funds cell = %d", cell(t, pool, idr, ff))
	}
	if got := fxRateOf(t, pool, res.Journal.ID); got != "18500.0000000000" {
		t.Errorf("stored fx_rate = %s", got)
	}
	wantClean(t, pool)
}

func TestFxTransfer_USDToIDRLandsInFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	ff := freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(usd, 50_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.FxTransfer(ctx, user, noKey, fxIn(usd, idr, 10_000, 1_850_000))
	if err != nil {
		t.Fatal(err)
	}
	if *res.Journal.FxRate != "18500" {
		t.Errorf("rate = %s, want IDR per USD whatever the direction", *res.Journal.FxRate)
	}
	if balance(t, pool, usd) != 40_000 || balance(t, pool, idr) != 1_850_000 || cell(t, pool, idr, ff) != 1_850_000 {
		t.Error("balances do not match")
	}
	if res.ReferenceRate != nil {
		t.Errorf("no rate is stored, reference = %s", *res.ReferenceRate)
	}
	wantClean(t, pool)
}

func TestFxTransfer_NamedEnvelopeOnTheBudgetedSide(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	food := newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(usd, 50_000)); err != nil {
		t.Fatal(err)
	}
	in := fxIn(usd, idr, 10_000, 1_850_000)
	in.ToEnvelopeID = &food
	if _, err := svc.FxTransfer(ctx, user, noKey, in); err != nil {
		t.Fatal(err)
	}
	if cell(t, pool, idr, food) != 1_850_000 {
		t.Error("the money did not land in the named Budget")
	}
}

func TestFxTransfer_DeviationWarning(t *testing.T) {
	for _, tt := range []struct {
		name string
		in   int64 // USD cents received for 1,850,000 IDR; the reference is 18500
		want bool
	}{
		{"same as the reference", 10_000, false},
		{"6% more IDR per USD", 9_434, true},
		{"6% fewer IDR per USD", 10_638, true},
	} {
		t.Run(tt.name, func(t *testing.T) {
			svc, pool := setup(t)
			ctx := context.Background()
			user := newUser(t, pool, false)
			idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
			seedRate(t, pool, "2026-12-15", "18500")
			if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
				t.Fatal(err)
			}
			res, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_850_000, tt.in))
			if err != nil {
				t.Fatal(err)
			}
			got := reflect.DeepEqual(res.Warnings, []string{ledger.WarningFxRateDeviation})
			if got != tt.want {
				t.Errorf("warnings = %v, want deviation %v", res.Warnings, tt.want)
			}
			if journals(t, pool, user) != 2 {
				t.Error("a warning must not block the transfer")
			}
		})
	}
}

// BR-33 compares exactly: 5% is not a deviation, one step beyond is.
func TestFxTransfer_DeviationBoundaryIsExact(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	seedRate(t, pool, "2026-12-15", "16000")
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 900_000_000)); err != nil {
		t.Fatal(err)
	}
	// 1000 USD (100000 cents) at exactly 16800 IDR is 16,800,000 IDR: 5% above 16000.
	res, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 16_800_000, 100_000))
	if err != nil || len(res.Warnings) != 0 {
		t.Fatalf("exactly 5%%: %v, %v", res.Warnings, err)
	}
	res, err = svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 16_800_001, 100_000))
	if err != nil || !reflect.DeepEqual(res.Warnings, []string{ledger.WarningFxRateDeviation}) {
		t.Fatalf("beyond 5%%: %v, %v", res.Warnings, err)
	}
}

func TestFxTransfer_ReferenceIsTheRateOfTheJournalDate(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	seedRate(t, pool, "2026-12-01", "15000")
	seedRate(t, pool, "2026-12-14", "18500")
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 5_000_000)); err != nil {
		t.Fatal(err)
	}
	in := fxIn(idr, usd, 1_500_000, 10_000) // 15000 per USD
	in.OccurredAt = time.Date(2026, 12, 5, 8, 0, 0, 0, time.UTC)
	res, err := svc.FxTransfer(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	if res.ReferenceRate == nil || *res.ReferenceRate != "15000" || len(res.Warnings) != 0 {
		t.Errorf("reference = %v warnings = %v, want the rate of 12-01", res.ReferenceRate, res.Warnings)
	}
}

func TestFxTransfer_Refusals(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	idr, idr2, usd := newAccount(t, pool, user, true), newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	foreign := newUSDAccount(t, pool, other)
	food := newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 1_000_000)); err != nil {
		t.Fatal(err)
	}

	withEnv := fxIn(idr, usd, 100_000, 600)
	withEnv.ToEnvelopeID = &food // a tracking account takes no envelope
	for _, tt := range []struct {
		name string
		in   ledger.FxTransferInput
		want error
	}{
		{"same currency", fxIn(idr, idr2, 100_000, 100_000), ledger.ErrSameCurrency},
		{"same account", fxIn(idr, idr, 100_000, 100_000), ledger.ErrSameSourceAndTarget},
		{"foreign account", fxIn(idr, foreign, 100_000, 600), ledger.ErrNotFound},
		{"insufficient funds", fxIn(idr, usd, 1_000_001, 6_000), ledger.ErrInsufficientFunds},
		{"envelope on a tracking account", withEnv, ledger.ErrEnvelopeNotAllowed},
	} {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.FxTransfer(ctx, user, noKey, tt.in); !errors.Is(err, tt.want) {
				t.Errorf("err = %v, want %v", err, tt.want)
			}
		})
	}
	if journals(t, pool, user) != 1 || balance(t, pool, idr) != 1_000_000 {
		t.Error("a refused transfer changed something")
	}
	wantClean(t, pool)
}

func TestFxTransfer_ArchivedAccount(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := pool.Exec(context.Background(), `UPDATE accounts SET is_archived = true WHERE id = $1`, usd); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.FxTransfer(context.Background(), user, noKey, fxIn(idr, usd, 100, 1)); !errors.Is(err, ledger.ErrArchived) {
		t.Errorf("err = %v", err)
	}
}

func TestFxTransfer_Validation(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	bad := fxIn(idr, usd, 0, ledger.MaxAmountMinor+1)
	bad.OccurredAt = now.AddDate(-6, 0, 0)
	_, err := svc.FxTransfer(context.Background(), user, noKey, bad)
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("err = %v", err)
	}
	got := map[string]string{}
	for _, f := range ve.Fields {
		got[f.Field] = f.Code
	}
	want := map[string]string{"amountOutMinor": "INVALID", "amountInMinor": "INVALID", "occurredAt": "INVALID"}
	if !reflect.DeepEqual(got, want) {
		t.Errorf("fields = %v, want %v", got, want)
	}
}

func TestFxTransfer_DemoLimit(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, true)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 1_000_000)); err != nil {
		t.Fatal(err)
	}
	if _, err := pool.Exec(ctx, `INSERT INTO journal_entries (user_id, type, occurred_at)
		SELECT $1, 'INCOME', now() FROM generate_series(1, $2)`, user, ledger.DemoJournalLimit-1); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 100_000, 600)); !errors.Is(err, ledger.ErrLimitReached) {
		t.Errorf("err = %v", err)
	}
}

func TestFxTransfer_ReplayPostsOnce(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	hash, err := idempotency.Hash("POST", "/transfers/fx", "replay")
	if err != nil {
		t.Fatal(err)
	}
	key := idempotency.Key{ID: uuid.New(), Hash: hash}

	first, err := svc.FxTransfer(ctx, user, key, fxIn(idr, usd, 1_850_000, 10_000))
	if err != nil {
		t.Fatal(err)
	}
	again, err := svc.FxTransfer(ctx, user, key, fxIn(idr, usd, 1_850_000, 10_000))
	if err != nil || !reflect.DeepEqual(first, again) {
		t.Fatalf("replay = %+v, %v, want %+v", again, err, first)
	}
	if journals(t, pool, user) != 2 || balance(t, pool, usd) != 10_000 {
		t.Error("the replay posted again")
	}
	other := idempotency.Key{ID: key.ID, Hash: "another request"}
	if _, err := svc.FxTransfer(ctx, user, other, fxIn(idr, usd, 1, 1)); !errors.Is(err, idempotency.ErrReused) {
		t.Errorf("reused key err = %v", err)
	}
}

// 50 transfers cross in both directions between two accounts: no deadlock, no balance below zero, and each
// currency's total moves by exactly what the successful transfers say.
func TestFxTransfer_ConcurrentCrossedTransfersKeepEveryTotal(t *testing.T) {
	svc, pool := setup(t)
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	const startIDR, startUSD = 5_000_000, 300_000
	if _, err := svc.Income(ctx, user, noKey, entry(idr, startIDR)); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Income(ctx, user, noKey, entry(usd, startUSD)); err != nil {
		t.Fatal(err)
	}

	var idrDelta, usdDelta, ok atomic.Int64
	var wg sync.WaitGroup
	for i := range 50 {
		wg.Go(func() {
			cents := int64(1_000 + i*37)
			rupiah := cents * 185
			var err error
			if i%2 == 0 {
				_, err = svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, rupiah, cents))
				if err == nil {
					idrDelta.Add(-rupiah)
					usdDelta.Add(cents)
				}
			} else {
				_, err = svc.FxTransfer(ctx, user, noKey, fxIn(usd, idr, cents, rupiah))
				if err == nil {
					idrDelta.Add(rupiah)
					usdDelta.Add(-cents)
				}
			}
			switch {
			case err == nil:
				ok.Add(1)
			case !errors.Is(err, ledger.ErrInsufficientFunds):
				t.Error(err)
			}
		})
	}
	wg.Wait()

	if ok.Load() == 0 {
		t.Fatal("no transfer succeeded")
	}
	if got := balance(t, pool, idr); got != startIDR+idrDelta.Load() || got < 0 {
		t.Errorf("IDR balance = %d, want %d", got, startIDR+idrDelta.Load())
	}
	if got := balance(t, pool, usd); got != startUSD+usdDelta.Load() || got < 0 {
		t.Errorf("USD balance = %d, want %d", got, startUSD+usdDelta.Load())
	}
	wantClean(t, pool)
}

// The same key sent from 20 goroutines posts one journal.
func TestFxTransfer_ConcurrentSameKeyPostsOnce(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	hash, _ := idempotency.Hash("POST", "/transfers/fx", "same")
	key := idempotency.Key{ID: uuid.New(), Hash: hash}
	var wg sync.WaitGroup
	for range 20 {
		wg.Go(func() {
			if _, err := svc.FxTransfer(ctx, user, key, fxIn(idr, usd, 185_000, 1_000)); err != nil {
				t.Error(err)
			}
		})
	}
	wg.Wait()
	if journals(t, pool, user) != 2 || balance(t, pool, usd) != 1_000 {
		t.Errorf("journals = %d, usd = %d", journals(t, pool, user), balance(t, pool, usd))
	}
	wantClean(t, pool)
}

func fxAmend(from, to uuid.UUID, out, in int64) ledger.AmendInput {
	return ledger.AmendInput{FromAccountID: &from, ToAccountID: &to, AmountMinor: out, AmountInMinor: in, OccurredAt: now}
}

func TestReverse_FxTransferGivesBothAccountsTheirMoneyBack(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	orig, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_850_000, 10_000))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Reverse(ctx, user, noKey, orig.Journal.ID); err != nil {
		t.Fatal(err)
	}
	if balance(t, pool, idr) != 2_000_000 || balance(t, pool, usd) != 0 {
		t.Errorf("balances = %d, %d", balance(t, pool, idr), balance(t, pool, usd))
	}
	wantClean(t, pool)
}

func TestAmend_FxTransferStoresTheNewRate(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	seedRate(t, pool, "2026-12-15", "18500")
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	orig, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_850_000, 10_000))
	if err != nil {
		t.Fatal(err)
	}

	res, err := svc.Amend(ctx, user, noKey, orig.Journal.ID, fxAmend(idr, usd, 1_900_000, 10_000))
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "FX_TRANSFER" || res.Journal.FxRate == nil || *res.Journal.FxRate != "19000" {
		t.Errorf("journal = %+v", res.Journal)
	}
	if res.ReferenceRate == nil || *res.ReferenceRate != "18500" || len(res.Warnings) != 0 {
		t.Errorf("reference = %v warnings = %v", res.ReferenceRate, res.Warnings)
	}
	if balance(t, pool, idr) != 100_000 || balance(t, pool, usd) != 10_000 {
		t.Errorf("balances = %d, %d", balance(t, pool, idr), balance(t, pool, usd))
	}
	if got := mustScan[string](t, pool, `SELECT fx_rate::text FROM journal_entries WHERE id = $1`, res.Journal.ID); got != "19000.0000000000" {
		t.Errorf("stored rate = %s", got)
	}
	wantClean(t, pool)
}

func TestAmend_FxTransferInputRules(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, idr2, usd := newAccount(t, pool, user, true), newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	fxJ, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_000_000, 5_000))
	if err != nil {
		t.Fatal(err)
	}

	missing := fxAmend(idr, usd, 1_000_000, 0)
	_, err = svc.Amend(ctx, user, noKey, fxJ.Journal.ID, missing)
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || ve.Fields[0].Field != "amountInMinor" || ve.Fields[0].Code != "REQUIRED" {
		t.Errorf("missing amountInMinor err = %v", err)
	}
	if _, err := svc.Amend(ctx, user, noKey, fxJ.Journal.ID, fxAmend(idr, idr2, 1_000, 1_000)); !errors.Is(err, ledger.ErrSameCurrency) {
		t.Errorf("same currency err = %v", err)
	}
	if journals(t, pool, user) != 2 || balance(t, pool, usd) != 5_000 {
		t.Error("a refused amend changed something")
	}

	income, err := svc.Income(ctx, user, noKey, entry(idr, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	in := ledger.AmendInput{AccountID: &idr, AmountMinor: 1_000, AmountInMinor: 5, OccurredAt: now}
	_, err = svc.Amend(ctx, user, noKey, income.Journal.ID, in)
	if !errors.As(err, &ve) || ve.Fields[0].Field != "amountInMinor" || ve.Fields[0].Code != "NOT_ALLOWED" {
		t.Errorf("amountInMinor on an income err = %v", err)
	}
	wantClean(t, pool)
}

func TestGet_FxTransferShowsItsRate(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	idr, usd := newAccount(t, pool, user, true), newUSDAccount(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(idr, 2_000_000)); err != nil {
		t.Fatal(err)
	}
	res, err := svc.FxTransfer(ctx, user, noKey, fxIn(idr, usd, 1_850_000, 10_003))
	if err != nil {
		t.Fatal(err)
	}
	got, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil || got.FxRate == nil || *got.FxRate != "18494.4516645006" {
		t.Errorf("fx rate = %v, %v", got.FxRate, err)
	}
	inc, err := svc.Get(ctx, user, mustScan[uuid.UUID](t, pool, `SELECT id FROM journal_entries WHERE type = 'INCOME'`))
	if err != nil || inc.FxRate != nil {
		t.Errorf("income fx rate = %v, %v", inc.FxRate, err)
	}
}
