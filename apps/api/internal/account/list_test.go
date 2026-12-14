package account_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
)

func mustWallet(t *testing.T, svc *account.Service, uid uuid.UUID, name, inst, cur string) account.Account {
	t.Helper()
	w, err := svc.Create(context.Background(), uid, account.CreateInput{
		Name: name, Type: "BANK", InstitutionName: inst, InstitutionCode: ptr("code-" + name),
		Currency: cur, IsBudgeted: ptr(false),
	})
	if err != nil {
		t.Fatalf("create wallet %s: %v", name, err)
	}
	return w
}

func mustPocket(t *testing.T, svc *account.Service, uid, parent uuid.UUID, name string) account.Account {
	t.Helper()
	p, err := svc.Create(context.Background(), uid, account.CreateInput{Name: name, ParentID: &parent})
	if err != nil {
		t.Fatalf("create pocket %s: %v", name, err)
	}
	return p
}

func sql(t *testing.T, pool *pgxpool.Pool, q string, args ...any) {
	t.Helper()
	if _, err := pool.Exec(context.Background(), q, args...); err != nil {
		t.Fatalf("exec %q: %v", q, err)
	}
}

func TestList_GroupsByInstitutionCaseInsensitive(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	a := mustWallet(t, svc, uid, "A", "Bank Jago", "IDR")
	b := mustWallet(t, svc, uid, "B", "Mandiri", "IDR")
	c := mustWallet(t, svc, uid, "C", "bank jago", "IDR")
	// Mandiri's wallet sorts first, so its group comes first.
	sql(t, pool, `UPDATE accounts SET sort_order = -1 WHERE id = $1`, b.ID)

	l, err := svc.List(ctx, uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if len(l.Groups) != 2 {
		t.Fatalf("groups = %d, want 2: %+v", len(l.Groups), l.Groups)
	}
	if l.Groups[0].InstitutionName != "Mandiri" || len(l.Groups[0].Accounts) != 1 || l.Groups[0].Accounts[0].ID != b.ID {
		t.Errorf("group 0 = %+v", l.Groups[0])
	}
	g := l.Groups[1]
	if g.InstitutionName != "Bank Jago" || g.InstitutionCode == nil || *g.InstitutionCode != "code-A" {
		t.Errorf("group 1 display = %q %v", g.InstitutionName, g.InstitutionCode)
	}
	if len(g.Accounts) != 2 || g.Accounts[0].ID != a.ID || g.Accounts[1].ID != c.ID {
		t.Errorf("group 1 accounts = %+v", g.Accounts)
	}
}

func TestList_PocketsNestedAndWalletBalanceIsSum(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	w := mustWallet(t, svc, uid, "Main", "BCA", "IDR")
	p1 := mustPocket(t, svc, uid, w.ID, "P1")
	p2 := mustPocket(t, svc, uid, w.ID, "P2")
	p3 := mustPocket(t, svc, uid, w.ID, "P3")
	plain := mustWallet(t, svc, uid, "Plain", "BCA", "IDR")
	sql(t, pool, `UPDATE accounts SET balance_minor = 1000 WHERE id = $1`, p1.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 2500 WHERE id = $1`, p2.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 42 WHERE id = $1`, plain.ID)
	sql(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, p3.ID)

	l, err := svc.List(ctx, uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if len(l.Groups) != 1 || len(l.Groups[0].Accounts) != 2 {
		t.Fatalf("want 1 group with 2 top-level accounts, got %+v", l.Groups)
	}
	gw := l.Groups[0].Accounts[0]
	if gw.ID != w.ID || gw.Balance != (account.Money{AmountMinor: 3500, Currency: "IDR"}) {
		t.Errorf("wallet = %+v", gw)
	}
	if len(gw.Pockets) != 2 || gw.Pockets[0].ID != p1.ID || gw.Pockets[1].ID != p2.ID {
		t.Errorf("pockets = %+v", gw.Pockets)
	}
	if gw.Pockets[0].ParentID == nil || *gw.Pockets[0].ParentID != w.ID || gw.Pockets[0].Pockets != nil {
		t.Errorf("pocket shape = %+v", gw.Pockets[0])
	}
	pw := l.Groups[0].Accounts[1]
	if pw.ID != plain.ID || pw.Balance.AmountMinor != 42 {
		t.Errorf("plain wallet = %+v", pw)
	}

	// With archived included, the archived pocket is nested too.
	l, err = svc.List(ctx, uid, true)
	if err != nil {
		t.Fatal(err)
	}
	if got := len(l.Groups[0].Accounts[0].Pockets); got != 3 {
		t.Errorf("includeArchived pockets = %d, want 3", got)
	}
	if got := l.Groups[0].Accounts[0].Balance.AmountMinor; got != 3500 {
		t.Errorf("includeArchived wallet balance = %d, want 3500", got)
	}
}

func TestList_TotalsPerCurrencyWalletsOnly(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	w := mustWallet(t, svc, uid, "Main", "BCA", "IDR")
	p1 := mustPocket(t, svc, uid, w.ID, "P1")
	p2 := mustPocket(t, svc, uid, w.ID, "P2")
	small := mustWallet(t, svc, uid, "Small", "BCA", "IDR")
	usd := mustWallet(t, svc, uid, "Dollar", "Wise", "USD")
	sql(t, pool, `UPDATE accounts SET balance_minor = 1000 WHERE id = $1`, p1.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 2500 WHERE id = $1`, p2.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, small.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 700 WHERE id = $1`, usd.ID)

	l, err := svc.List(ctx, uid, false)
	if err != nil {
		t.Fatal(err)
	}
	wantTotals := []account.Money{{AmountMinor: 3600, Currency: "IDR"}, {AmountMinor: 700, Currency: "USD"}}
	if len(l.Totals) != 2 || l.Totals[0] != wantTotals[0] || l.Totals[1] != wantTotals[1] {
		t.Errorf("totals = %+v, want %+v", l.Totals, wantTotals)
	}
	if len(l.Groups) != 2 {
		t.Fatalf("groups = %+v", l.Groups)
	}
	if st := l.Groups[0].Subtotals; len(st) != 1 || st[0] != wantTotals[0] {
		t.Errorf("BCA subtotals = %+v", st)
	}
	if st := l.Groups[1].Subtotals; len(st) != 1 || st[0] != wantTotals[1] {
		t.Errorf("Wise subtotals = %+v", st)
	}
}

func TestList_EmptyIsNonNil(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.Groups == nil || l.Totals == nil || len(l.Groups) != 0 || len(l.Totals) != 0 {
		t.Errorf("want empty non-nil slices, got %#v", l)
	}
}

func TestList_OnlyOwnAccounts(t *testing.T) {
	svc, pool := setup(t)
	a := newUser(t, pool, false, "IDR")
	b := newUser(t, pool, false, "IDR")
	mine := mustWallet(t, svc, a, "Mine", "BCA", "IDR")
	mustWallet(t, svc, b, "Theirs", "Mandiri", "IDR")

	l, err := svc.List(context.Background(), a, true)
	if err != nil {
		t.Fatal(err)
	}
	if len(l.Groups) != 1 || len(l.Groups[0].Accounts) != 1 || l.Groups[0].Accounts[0].ID != mine.ID {
		t.Errorf("list leaked or lost accounts: %+v", l.Groups)
	}
}

func TestGet_WalletWithPockets_And_Pocket(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	w := mustWallet(t, svc, uid, "Main", "BCA", "IDR")
	p1 := mustPocket(t, svc, uid, w.ID, "P1")
	p2 := mustPocket(t, svc, uid, w.ID, "P2")
	sql(t, pool, `UPDATE accounts SET balance_minor = 1000 WHERE id = $1`, p1.ID)
	sql(t, pool, `UPDATE accounts SET balance_minor = 2500 WHERE id = $1`, p2.ID)

	gw, err := svc.Get(ctx, uid, w.ID)
	if err != nil {
		t.Fatal(err)
	}
	if gw.ID != w.ID || gw.Balance.AmountMinor != 3500 || len(gw.Pockets) != 2 {
		t.Errorf("wallet = %+v", gw)
	}

	gp, err := svc.Get(ctx, uid, p1.ID)
	if err != nil {
		t.Fatal(err)
	}
	if gp.ID != p1.ID || gp.ParentID == nil || *gp.ParentID != w.ID || gp.Pockets != nil || gp.Balance.AmountMinor != 1000 {
		t.Errorf("pocket = %+v", gp)
	}

	// Archived accounts stay readable by id.
	sql(t, pool, `UPDATE accounts SET balance_minor = 0, is_archived = true WHERE id = $1`, p2.ID)
	ga, err := svc.Get(ctx, uid, p2.ID)
	if err != nil || !ga.IsArchived {
		t.Fatalf("archived pocket: %+v %v", ga, err)
	}
	gw, err = svc.Get(ctx, uid, w.ID)
	if err != nil || len(gw.Pockets) != 1 || gw.Balance.AmountMinor != 1000 {
		t.Errorf("wallet after archiving a pocket = %+v %v", gw, err)
	}
}

func TestGet_ForeignOrUnknownIs404(t *testing.T) {
	svc, pool := setup(t)
	a := newUser(t, pool, false, "IDR")
	b := newUser(t, pool, false, "IDR")
	theirs := mustWallet(t, svc, b, "Theirs", "BCA", "IDR")

	for _, id := range []uuid.UUID{theirs.ID, uuid.New()} {
		if _, err := svc.Get(context.Background(), a, id); !errors.Is(err, account.ErrNotFound) {
			t.Errorf("Get(%s) err = %v, want ErrNotFound", id, err)
		}
	}
}
