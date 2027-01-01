package wealth_test

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

func ptr[T any](v T) *T { return &v }

func newUser(t *testing.T, pool *pgxpool.Pool, demo bool, base string) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	var err error
	if demo {
		err = pool.QueryRow(context.Background(), `INSERT INTO users
			(display_name, role, base_currency, is_demo, demo_expires_at, is_onboarded, income_frequency)
			VALUES ('Demo', 'DEMO', $1, true, $2, true, 'DAILY') RETURNING id`,
			base, time.Now().Add(time.Hour)).Scan(&id)
	} else {
		err = pool.QueryRow(context.Background(), `INSERT INTO users
			(email, password_hash, display_name, base_currency, is_onboarded, income_frequency)
			VALUES ($1, 'x', 'User', $2, true, 'DAILY') RETURNING id`, fmt.Sprintf("u%s@example.com", uuid.NewString()), base).Scan(&id)
	}
	if err != nil {
		t.Fatalf("newUser: %v", err)
	}
	return id
}

func setup(t *testing.T) (*wealth.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return wealth.NewService(pool, nil, time.Now), pool
}

func stock(name string) wealth.CreateInput {
	return wealth.CreateInput{Class: "STOCK", Name: name, Symbol: ptr("BBCA"), Quantity: "250", AvgBuyPrice: ptr("4000"),
		CurrentPrice: "4510", QuoteCurrency: "IDR"}
}

func wantFields(t *testing.T, err error, want ...auth.FieldError) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("want ValidationError, got %v", err)
	}
	if len(ve.Fields) != len(want) {
		t.Fatalf("field errors = %+v, want %+v", ve.Fields, want)
	}
	for _, w := range want {
		found := false
		for _, f := range ve.Fields {
			found = found || f == w
		}
		if !found {
			t.Errorf("missing field error %+v in %+v", w, ve.Fields)
		}
	}
}

func TestCreate_ValuesAndNormalises(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	in := stock("  Bank Central Asia  ")
	in.Quantity, in.CurrentPrice, in.AvgBuyPrice = "250.00", "4510.5000", ptr("4000.0")
	a, err := svc.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatal(err)
	}
	if a.Name != "Bank Central Asia" || a.Quantity != "250" || a.CurrentPrice != "4510.5" || *a.AvgBuyPrice != "4000" {
		t.Errorf("asset = %+v", a)
	}
	// 250 x 4510.5 = 1,127,625; cost 250 x 4000 = 1,000,000.
	if a.Value.AmountMinor != 1_127_625 || a.Value.Currency != "IDR" || a.Cost.AmountMinor != 1_000_000 ||
		a.PnL.AmountMinor != 127_625 || *a.PnLPct != "12.8" {
		t.Errorf("figures = value %+v cost %+v pnl %+v %v", a.Value, a.Cost, a.PnL, a.PnLPct)
	}
	if a.Version != 0 || a.IsArchived || a.ID == uuid.Nil || a.PriceUpdatedAt.IsZero() {
		t.Errorf("asset = %+v", a)
	}
}

func TestCreate_NoAvgBuyPriceMeansNoPnL(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	in := stock("Gold bar")
	in.AvgBuyPrice = nil
	a, err := svc.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatal(err)
	}
	if a.Cost != nil || a.PnL != nil || a.PnLPct != nil || a.AvgBuyPrice != nil {
		t.Errorf("cost, pnl and pct must all be nil: %+v", a)
	}
}

func TestCreate_ValidationListsEveryField(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	_, err := svc.Create(context.Background(), uid, wealth.CreateInput{
		Class: "BOND", Name: " ", Quantity: "-1", AvgBuyPrice: ptr("1e3"), CurrentPrice: "", QuoteCurrency: "EUR",
		Symbol: ptr(strings.Repeat("x", 21)), Note: ptr(strings.Repeat("n", 141)),
	})
	wantFields(t, err,
		auth.FieldError{Field: "assetClass", Code: "INVALID"}, auth.FieldError{Field: "name", Code: "REQUIRED"},
		auth.FieldError{Field: "quantity", Code: "INVALID"}, auth.FieldError{Field: "avgBuyPrice", Code: "INVALID"},
		auth.FieldError{Field: "currentPrice", Code: "REQUIRED"}, auth.FieldError{Field: "quoteCurrency", Code: "INVALID"},
		auth.FieldError{Field: "symbol", Code: "TOO_LONG"}, auth.FieldError{Field: "note", Code: "TOO_LONG"})

	_, err = svc.Create(context.Background(), uid, wealth.CreateInput{})
	wantFields(t, err, auth.FieldError{Field: "assetClass", Code: "REQUIRED"}, auth.FieldError{Field: "name", Code: "REQUIRED"},
		auth.FieldError{Field: "quantity", Code: "REQUIRED"}, auth.FieldError{Field: "currentPrice", Code: "REQUIRED"},
		auth.FieldError{Field: "quoteCurrency", Code: "REQUIRED"})
}

func TestCreate_QuantityMustBePositive(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	in := stock("Zero")
	in.Quantity = "0"
	_, err := svc.Create(context.Background(), uid, in)
	wantFields(t, err, auth.FieldError{Field: "quantity", Code: "INVALID"})
}

func TestCreate_DepositAndDebtTakeQuantityOne(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	for _, class := range []string{"DEPOSIT", "DEBT"} {
		in := wealth.CreateInput{Class: class, Name: class, CurrentPrice: "5000000", QuoteCurrency: "IDR"}
		a, err := svc.Create(ctx, uid, in) // quantity left out means 1
		if err != nil || a.Quantity != "1" || a.Value.AmountMinor != 5_000_000 {
			t.Fatalf("%s: %+v %v", class, a, err)
		}
		in.Quantity = "2"
		_, err = svc.Create(ctx, uid, in)
		wantFields(t, err, auth.FieldError{Field: "quantity", Code: "INVALID"})
		in.Quantity = "1.0"
		if _, err = svc.Create(ctx, uid, in); err != nil {
			t.Fatalf("%s quantity 1.0: %v", class, err)
		}
	}
}

func TestCreate_MaturityAndInterestOnlyForDepositAndDebt(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	day := time.Date(2027, 6, 30, 0, 0, 0, 0, time.UTC)

	in := stock("Saham")
	in.MaturityDate, in.InterestRatePct = &day, ptr("5.5")
	_, err := svc.Create(ctx, uid, in)
	wantFields(t, err, auth.FieldError{Field: "maturityDate", Code: "NOT_ALLOWED"}, auth.FieldError{Field: "interestRatePct", Code: "NOT_ALLOWED"})

	for _, class := range []string{"DEPOSIT", "DEBT"} {
		a, err := svc.Create(ctx, uid, wealth.CreateInput{Class: class, Name: class, CurrentPrice: "100", QuoteCurrency: "IDR",
			MaturityDate: &day, InterestRatePct: ptr("5.500")})
		if err != nil || !a.MaturityDate.Equal(day) || *a.InterestRatePct != "5.5" {
			t.Fatalf("%s: %+v %v", class, a, err)
		}
	}
	_, err = svc.Create(ctx, uid, wealth.CreateInput{Class: "DEPOSIT", Name: "x", CurrentPrice: "1", QuoteCurrency: "IDR", InterestRatePct: ptr("100.001")})
	wantFields(t, err, auth.FieldError{Field: "interestRatePct", Code: "INVALID"})
}

func TestCreate_ValueTooLarge(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	in := stock("Huge")
	in.Quantity, in.CurrentPrice = "9999999999", "9999999999"
	_, err := svc.Create(context.Background(), uid, in)
	wantFields(t, err, auth.FieldError{Field: "currentPrice", Code: "INVALID"}, auth.FieldError{Field: "avgBuyPrice", Code: "INVALID"})
}

func fillAssets(t *testing.T, pool *pgxpool.Pool, uid uuid.UUID, n int, archived bool) {
	t.Helper()
	_, err := pool.Exec(context.Background(), `INSERT INTO assets (user_id, asset_class, name, quantity, current_price, quote_currency, is_archived)
		SELECT $1, 'GOLD', 'g' || i, 1, 1, 'IDR', $3 FROM generate_series(1, $2) i`, uid, n, archived)
	if err != nil {
		t.Fatal(err)
	}
}

func TestCreate_Limits(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	for _, tt := range []struct {
		demo  bool
		limit int
	}{{false, wealth.LimitUser}, {true, wealth.LimitDemo}} {
		uid := newUser(t, pool, tt.demo, "IDR")
		fillAssets(t, pool, uid, 7, true) // archived ones do not count
		fillAssets(t, pool, uid, tt.limit-1, false)
		if _, err := svc.Create(ctx, uid, stock("last")); err != nil {
			t.Fatalf("demo=%v: asset %d: %v", tt.demo, tt.limit, err)
		}
		if _, err := svc.Create(ctx, uid, stock("over")); !errors.Is(err, wealth.ErrLimitReached) {
			t.Fatalf("demo=%v: err = %v, want ErrLimitReached", tt.demo, err)
		}
	}
	if wealth.LimitUser != 100 || wealth.LimitDemo != 50 {
		t.Errorf("limits = %d, %d", wealth.LimitUser, wealth.LimitDemo)
	}
}

func TestUpdate_BumpsVersionAndPriceDate(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, _ := svc.Create(ctx, uid, stock("BBCA"))
	if _, err := pool.Exec(ctx, `UPDATE assets SET price_updated_at = now() - interval '10 days' WHERE id = $1`, a.ID); err != nil {
		t.Fatal(err)
	}
	old, _ := svc.List(ctx, uid, wealth.ListInput{})
	oldAt := old[0].Assets[0].PriceUpdatedAt

	b, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 0, Name: ptr("BCA"), Note: ptr("long term")})
	if err != nil || b.Version != 1 || b.Name != "BCA" || *b.Note != "long term" || !b.PriceUpdatedAt.Equal(oldAt) {
		t.Fatalf("name only: %+v %v", b, err)
	}
	c, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 1, CurrentPrice: ptr("4600"), Quantity: ptr("300")})
	if err != nil || c.Version != 2 || c.CurrentPrice != "4600" || c.Value.AmountMinor != 1_380_000 || !c.PriceUpdatedAt.After(oldAt) {
		t.Fatalf("price: %+v %v", c, err)
	}
}

func TestUpdate_ClearsOptionalFields(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, _ := svc.Create(ctx, uid, stock("BBCA"))
	b, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 0, AvgBuyPrice: ptr(""), Symbol: ptr(""), Note: ptr("")})
	if err != nil || b.AvgBuyPrice != nil || b.Symbol != nil || b.Note != nil || b.Cost != nil || b.PnL != nil || b.PnLPct != nil {
		t.Fatalf("cleared: %+v %v", b, err)
	}
}

func TestUpdate_Errors(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid, other := newUser(t, pool, false, "IDR"), newUser(t, pool, false, "IDR")
	a, _ := svc.Create(ctx, uid, stock("BBCA"))

	if _, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 5, Name: ptr("x")}); !errors.Is(err, wealth.ErrVersionConflict) {
		t.Errorf("stale version: %v", err)
	}
	if _, err := svc.Update(ctx, other, a.ID, wealth.UpdateInput{Version: 0, Name: ptr("x")}); !errors.Is(err, wealth.ErrNotFound) {
		t.Errorf("foreign id: %v", err)
	}
	if _, err := svc.Update(ctx, uid, uuid.New(), wealth.UpdateInput{Version: 0}); !errors.Is(err, wealth.ErrNotFound) {
		t.Errorf("unknown id: %v", err)
	}
	// The merged result is validated: a STOCK takes no maturity date, and a quantity of 0 is refused.
	day := time.Date(2027, 1, 1, 0, 0, 0, 0, time.UTC)
	_, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 0, MaturityDate: &day, Quantity: ptr("0"), Name: ptr(" ")})
	wantFields(t, err, auth.FieldError{Field: "maturityDate", Code: "NOT_ALLOWED"}, auth.FieldError{Field: "quantity", Code: "INVALID"},
		auth.FieldError{Field: "name", Code: "REQUIRED"})
	d, _ := svc.Create(ctx, uid, wealth.CreateInput{Class: "DEPOSIT", Name: "TD", CurrentPrice: "1000", QuoteCurrency: "IDR"})
	_, err = svc.Update(ctx, uid, d.ID, wealth.UpdateInput{Version: 0, Quantity: ptr("2")})
	wantFields(t, err, auth.FieldError{Field: "quantity", Code: "INVALID"})

	if err := svc.Archive(ctx, uid, a.ID); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 1, Name: ptr("x")}); !errors.Is(err, wealth.ErrArchived) {
		t.Errorf("archived: %v", err)
	}
}

func TestArchive(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid, other := newUser(t, pool, false, "IDR"), newUser(t, pool, false, "IDR")
	a, _ := svc.Create(ctx, uid, stock("BBCA"))

	if err := svc.Archive(ctx, other, a.ID); !errors.Is(err, wealth.ErrNotFound) {
		t.Errorf("foreign id: %v", err)
	}
	if err := svc.Archive(ctx, uid, a.ID); err != nil {
		t.Fatal(err)
	}
	if err := svc.Archive(ctx, uid, a.ID); !errors.Is(err, wealth.ErrArchived) {
		t.Errorf("twice: %v", err)
	}
	if g, _ := svc.List(ctx, uid, wealth.ListInput{}); len(g) != 0 {
		t.Errorf("active list = %+v", g)
	}
	g, _ := svc.List(ctx, uid, wealth.ListInput{IncludeArchived: true})
	if len(g) != 1 || !g[0].Assets[0].IsArchived {
		t.Errorf("archived list = %+v", g)
	}
	// Archiving frees a slot under the limit.
	fillAssets(t, pool, uid, wealth.LimitUser, false)
	if _, err := svc.Create(ctx, uid, stock("x")); !errors.Is(err, wealth.ErrLimitReached) {
		t.Errorf("limit: %v", err)
	}
}

func TestList_GroupsByClassAndIsolatesUsers(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid, other := newUser(t, pool, false, "IDR"), newUser(t, pool, false, "IDR")
	for _, in := range []wealth.CreateInput{
		{Class: "GOLD", Name: "Antam", Quantity: "10", CurrentPrice: "1400000", QuoteCurrency: "IDR"},
		stock("BBCA"), stock("TLKM"),
		{Class: "DEBT", Name: "KPR", CurrentPrice: "100", QuoteCurrency: "USD"},
	} {
		if _, err := svc.Create(ctx, uid, in); err != nil {
			t.Fatal(err)
		}
	}
	if _, err := svc.Create(ctx, other, stock("THEIRS")); err != nil {
		t.Fatal(err)
	}

	g, err := svc.List(ctx, uid, wealth.ListInput{})
	if err != nil {
		t.Fatal(err)
	}
	var order []string
	for _, grp := range g {
		order = append(order, fmt.Sprintf("%s:%d", grp.Class, len(grp.Assets)))
	}
	if got := strings.Join(order, " "); got != "STOCK:2 GOLD:1 DEBT:1" {
		t.Errorf("groups = %s", got)
	}
	if g[0].Assets[0].Name != "BBCA" || g[0].Assets[1].Name != "TLKM" {
		t.Errorf("order inside a group is oldest first: %+v", g[0].Assets)
	}

	f, err := svc.List(ctx, uid, wealth.ListInput{Class: ptr("GOLD")})
	if err != nil || len(f) != 1 || f[0].Class != "GOLD" {
		t.Errorf("class filter = %+v %v", f, err)
	}
	_, err = svc.List(ctx, uid, wealth.ListInput{Class: ptr("BOND")})
	wantFields(t, err, auth.FieldError{Field: "assetClass", Code: "INVALID"})
}

// ADR-0073: only a coin or gold the server knows can follow the market.
func TestFollowsMarket(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	in := wealth.CreateInput{Class: "CRYPTO", Name: "Bitcoin", Symbol: ptr("btc"), Quantity: "0.5", CurrentPrice: "900000000", QuoteCurrency: "IDR", FollowsMarket: true}
	a, err := svc.Create(ctx, uid, in)
	if err != nil || !a.FollowsMarket || *a.Symbol != "BTC" {
		t.Fatalf("create = %+v, %v", a, err)
	}
	for _, bad := range []struct {
		class  string
		symbol *string
	}{{"CRYPTO", nil}, {"CRYPTO", ptr("NOPE")}, {"STOCK", ptr("BTC")}} {
		in := in
		in.Class, in.Symbol = bad.class, bad.symbol
		_, err := svc.Create(ctx, uid, in)
		wantFields(t, err, auth.FieldError{Field: "followsMarket", Code: "NOT_ALLOWED"})
	}
	_, err = svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 0, Symbol: ptr("")})
	wantFields(t, err, auth.FieldError{Field: "followsMarket", Code: "NOT_ALLOWED"})
	if a, err = svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 0, FollowsMarket: ptr(false), Symbol: ptr("")}); err != nil || a.FollowsMarket || a.Symbol != nil {
		t.Fatalf("stop = %+v, %v", a, err)
	}
	if a, err = svc.Update(ctx, uid, a.ID, wealth.UpdateInput{Version: 1, FollowsMarket: ptr(true), Symbol: ptr("ETH")}); err != nil || !a.FollowsMarket || *a.Symbol != "ETH" {
		t.Fatalf("again = %+v, %v", a, err)
	}
}
