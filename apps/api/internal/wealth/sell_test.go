package wealth_test

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/report"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

func wallet(t *testing.T, pool *pgxpool.Pool, uid uuid.UUID, currency string, budgeted bool) uuid.UUID {
	t.Helper()
	a, err := account.NewService(pool).Create(context.Background(), uid, account.CreateInput{
		Name: currency, Type: "CASH", InstitutionName: "Cash", Currency: currency, IsBudgeted: &budgeted,
	})
	if err != nil {
		t.Fatal(err)
	}
	return a.ID
}

func saleKey(t *testing.T) idempotency.Key {
	t.Helper()
	h, err := idempotency.Hash("POST", "/assets/x/sell", "")
	if err != nil {
		t.Fatal(err)
	}
	return idempotency.Key{ID: uuid.New(), Hash: h}
}

func onlyCoin(t *testing.T, s *wealth.Service, uid uuid.UUID, quantity string) wealth.Asset {
	t.Helper()
	in := coin("Bitcoin", quantity, "900", "1000")
	in.Symbol = ptr("BTC")
	a, err := s.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatal(err)
	}
	return a
}

// want reports the balance and the sales of the user, and that the books still add up.
func wantBooks(t *testing.T, pool *pgxpool.Pool, uid, acct uuid.UUID, balance int64, sales int) {
	t.Helper()
	var got int64
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT balance_minor,
		(SELECT count(*) FROM journal_entries WHERE user_id = $2 AND type = 'ASSET_SALE') FROM accounts WHERE id = $1`, acct, uid).Scan(&got, &n); err != nil {
		t.Fatal(err)
	}
	if got != balance || n != sales {
		t.Errorf("balance %d with %d sales, want %d with %d", got, n, balance, sales)
	}
	if broken, err := ledger.Reconcile(context.Background(), pool); err != nil || len(broken) > 0 {
		t.Errorf("reconcile: %v %v", broken, err)
	}
}

func TestSell_MovesUnitsIntoMoney(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	acct := wallet(t, pool, uid, "IDR", true)
	btc := onlyCoin(t, s, uid, "0.5")
	k := saleKey(t)
	in := wealth.SellInput{Version: btc.Version, Quantity: "0.2", AccountID: acct, AmountMinor: 190}

	first, err := s.Sell(ctx, uid, k, btc.ID, in)
	if err != nil {
		t.Fatal(err)
	}
	if first.Asset.Quantity != "0.3" || *first.Asset.AvgBuyPrice != "900" || first.AccountBalanceMinor != 190 {
		t.Errorf("sale = %+v", first)
	}
	// A retry answers the same sale and sells nothing more, though the version has moved on.
	again, err := s.Sell(ctx, uid, k, btc.ID, in)
	if err != nil || again.JournalID != first.JournalID {
		t.Errorf("replay = %+v, %v", again, err)
	}
	wantBooks(t, pool, uid, acct, 190, 1)

	j, err := ledger.NewService(pool, time.Now).Get(ctx, uid, first.JournalID)
	if err != nil {
		t.Fatal(err)
	}
	if j.Type != "ASSET_SALE" || j.Note == nil || *j.Note != "0.2 BTC" || len(j.Postings) != 1 || j.Postings[0].EnvelopeID == nil {
		t.Errorf("journal = %+v", j)
	}
	// BR-35: the proceeds are no income.
	sum, err := report.NewService(pool, time.Now).Summary(ctx, uid, "")
	if err != nil || sum.PeriodInflowMinor != 0 {
		t.Errorf("inflow = %+v, %v", sum, err)
	}
	// The mirror would take the money back and leave the units gone.
	rk := saleKey(t)
	if _, err := ledger.NewService(pool, time.Now).Reverse(ctx, uid, rk, first.JournalID); !errors.Is(err, ledger.ErrNotReversible) {
		t.Errorf("reverse = %v, want not reversible", err)
	}
}

func TestSell_AllOfItIntoAnotherCurrency(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	usd := wallet(t, pool, uid, "USD", false)
	btc := onlyCoin(t, s, uid, "2")
	r, err := s.Sell(context.Background(), uid, saleKey(t), btc.ID, wealth.SellInput{Quantity: "2", AccountID: usd, AmountMinor: 1250, Note: ptr("Jual semua")})
	if err != nil {
		t.Fatal(err)
	}
	if !r.Asset.IsArchived || r.Asset.Quantity != "2" {
		t.Errorf("asset = %+v", r.Asset)
	}
	wantBooks(t, pool, uid, usd, 1250, 1)
}

func TestSell_RefusalsWriteNothing(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	uid, other := newUser(t, pool, false, "IDR"), newUser(t, pool, false, "IDR")
	acct, foreign := wallet(t, pool, uid, "IDR", true), wallet(t, pool, other, "IDR", true)
	btc := onlyCoin(t, s, uid, "1")
	debt, err := s.Create(ctx, uid, wealth.CreateInput{Class: "DEBT", Name: "KPR", CurrentPrice: "100", QuoteCurrency: "IDR"})
	if err != nil {
		t.Fatal(err)
	}
	ok := wealth.SellInput{Quantity: "1", AccountID: acct, AmountMinor: 100}
	with := func(f func(*wealth.SellInput)) wealth.SellInput { in := ok; f(&in); return in }

	for name, c := range map[string]struct {
		user, asset uuid.UUID
		in          wealth.SellInput
		is          error
		field       *auth.FieldError
	}{
		"no quantity":     {uid, btc.ID, with(func(i *wealth.SellInput) { i.Quantity = "0" }), nil, &auth.FieldError{Field: "quantity", Code: "INVALID"}},
		"more than held":  {uid, btc.ID, with(func(i *wealth.SellInput) { i.Quantity = "1.00000001" }), nil, &auth.FieldError{Field: "quantity", Code: "INSUFFICIENT"}},
		"no money":        {uid, btc.ID, with(func(i *wealth.SellInput) { i.AmountMinor = 0 }), nil, &auth.FieldError{Field: "amountMinor", Code: "INVALID"}},
		"a debt":          {uid, debt.ID, ok, nil, &auth.FieldError{Field: "id", Code: "NOT_ALLOWED"}},
		"stale version":   {uid, btc.ID, with(func(i *wealth.SellInput) { i.Version = 7 }), wealth.ErrVersionConflict, nil},
		"another's asset": {other, btc.ID, with(func(i *wealth.SellInput) { i.AccountID = foreign }), wealth.ErrNotFound, nil},
		"another's money": {uid, btc.ID, with(func(i *wealth.SellInput) { i.AccountID = foreign }), ledger.ErrNotFound, nil},
	} {
		_, err := s.Sell(ctx, c.user, saleKey(t), c.asset, c.in)
		if c.field != nil {
			wantFields(t, err, *c.field)
		} else if !errors.Is(err, c.is) {
			t.Errorf("%s: %v, want %v", name, err, c.is)
		}
	}
	wantBooks(t, pool, uid, acct, 0, 0)
	groups, err := s.List(ctx, uid, wealth.ListInput{Class: ptr("CRYPTO")})
	if err != nil || groups[0].Assets[0].Version != 0 {
		t.Errorf("a refusal touched the asset: %+v %v", groups, err)
	}
}

// Twenty sales of the same units at once: one sells, the rest see a stale version, and the money matches.
func TestSell_AtOnce(t *testing.T) {
	pool := testdb.New(t)
	s := wealth.NewService(pool, nil, time.Now)
	uid := newUser(t, pool, true, "IDR")
	acct := wallet(t, pool, uid, "IDR", true)
	btc := onlyCoin(t, s, uid, "5")
	errs := make([]error, 20)
	keys := make([]idempotency.Key, len(errs))
	for i := range keys {
		keys[i] = saleKey(t)
	}
	var wg sync.WaitGroup
	for i := range errs {
		wg.Go(func() {
			_, errs[i] = s.Sell(context.Background(), uid, keys[i], btc.ID, wealth.SellInput{Quantity: "1", AccountID: acct, AmountMinor: 100})
		})
	}
	wg.Wait()
	won := 0
	for _, err := range errs {
		if err == nil {
			won++
		} else if !errors.Is(err, wealth.ErrVersionConflict) {
			t.Errorf("err = %v", err)
		}
	}
	if won != 1 {
		t.Errorf("%d sales, want 1", won)
	}
	wantBooks(t, pool, uid, acct, 100, 1)
}
