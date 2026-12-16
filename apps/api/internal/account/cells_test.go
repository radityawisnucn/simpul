package account_test

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
)

// cells puts an offsetting pair in the account: the balance stays 0, the cells do not.
func cells(t *testing.T, pool *pgxpool.Pool, uid, accountID uuid.UUID) {
	t.Helper()
	ctx := context.Background()
	var other uuid.UUID
	if err := pool.QueryRow(ctx, `INSERT INTO envelopes (user_id, name, kind)
		VALUES ($1, $2, 'NEEDS') RETURNING id`, uid, "b"+accountID.String()[:8]).Scan(&other); err != nil {
		t.Fatal(err)
	}
	if _, err := pool.Exec(ctx, `INSERT INTO account_envelope_balances (account_id, envelope_id, user_id, balance_minor)
		SELECT $1, id, user_id, CASE WHEN is_system THEN 500 ELSE -500 END
		FROM envelopes WHERE user_id = $2 AND (is_system OR id = $3)`, accountID, uid, other); err != nil {
		t.Fatal(err)
	}
}

func TestGet_Cells(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	wallet, err := svc.Create(ctx, uid, walletInput("Jago"))
	if err != nil {
		t.Fatal(err)
	}
	pocket, err := svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &wallet.ID})
	if err != nil {
		t.Fatal(err)
	}
	cells(t, pool, uid, pocket.ID)

	got, err := svc.Get(ctx, uid, wallet.ID)
	if err != nil {
		t.Fatal(err)
	}
	if len(got.Cells) != 0 || len(got.Pockets) != 1 || len(got.Pockets[0].Cells) != 2 {
		t.Fatalf("wallet cells %+v, pockets %+v", got.Cells, got.Pockets)
	}
	sum := got.Pockets[0].Cells[0].Balance.AmountMinor + got.Pockets[0].Cells[1].Balance.AmountMinor
	if sum != 0 || got.Pockets[0].Cells[0].Balance.Currency != "IDR" {
		t.Errorf("cells = %+v", got.Pockets[0].Cells)
	}
}

// INV-7 and BR-11: a zero balance is not enough, every cell must be zero.
func TestArchiveAndToggle_NeedZeroCells(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, err := svc.Create(ctx, uid, walletInput("Jago"))
	if err != nil {
		t.Fatal(err)
	}
	cells(t, pool, uid, a.ID)

	if err := svc.Archive(ctx, uid, a.ID); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Errorf("archive: %v, want ErrAccountNotEmpty", err)
	}
	_, err = svc.Update(ctx, uid, a.ID, account.UpdateInput{Version: a.Version, IsBudgeted: ptr(false)})
	if !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Errorf("toggle: %v, want ErrAccountNotEmpty", err)
	}
}

// INV-9: a Wallet that takes its first Pocket keeps nothing, in cells too: they move even when the balance is zero.
func TestCreatePocket_MovesWalletCellsOfZeroBalance(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, err := svc.Create(ctx, uid, walletInput("Jago"))
	if err != nil {
		t.Fatal(err)
	}
	cells(t, pool, uid, a.ID)

	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &a.ID})
	if err != nil {
		t.Fatal(err)
	}
	if mustScan[int](t, pool, `SELECT count(*) FROM account_envelope_balances WHERE account_id = $1 AND balance_minor <> 0`, a.ID) != 0 {
		t.Error("the Wallet keeps a non-zero cell")
	}
	if mustScan[int](t, pool, `SELECT count(*) FROM account_envelope_balances WHERE account_id = $1 AND balance_minor <> 0`, p.ID) != 2 {
		t.Error("the Pocket did not receive both cells")
	}
}

// The money of one Pocket does not stop the next one.
func TestCreatePocket_AllowsMoneyInSiblings(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, err := svc.Create(ctx, uid, walletInput("Jago"))
	if err != nil {
		t.Fatal(err)
	}
	first, err := svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &a.ID})
	if err != nil {
		t.Fatal(err)
	}
	cells(t, pool, uid, first.ID)

	if _, err := svc.Create(ctx, uid, account.CreateInput{Name: "Tabungan", ParentID: &a.ID}); err != nil {
		t.Fatal(err)
	}
}

// A Pocket created while archive or toggle waits on its Wallet would be missed by the tree lock,
// so both must take the user lock that account creation takes.
func TestArchiveAndToggle_WaitForAnAccountBeingCreated(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()
	a, err := svc.Create(ctx, uid, walletInput("Jago"))
	if err != nil {
		t.Fatal(err)
	}

	waits := func(name string, op func() error) {
		t.Helper()
		tx, err := pool.Begin(ctx)
		if err != nil {
			t.Fatal(err)
		}
		defer func() { _ = tx.Rollback(ctx) }()
		if _, err := tx.Exec(ctx, `SELECT id FROM users WHERE id = $1 FOR NO KEY UPDATE`, uid); err != nil {
			t.Fatal(err)
		}
		done := make(chan error, 1)
		go func() { done <- op() }()
		select {
		case err := <-done:
			t.Errorf("%s did not wait for the user lock: %v", name, err)
			return
		case <-time.After(300 * time.Millisecond):
		}
		if err := tx.Commit(ctx); err != nil {
			t.Fatal(err)
		}
		if err := <-done; err != nil {
			t.Errorf("%s: %v", name, err)
		}
	}
	waits("toggle", func() error {
		_, err := svc.Update(ctx, uid, a.ID, account.UpdateInput{Version: a.Version, IsBudgeted: ptr(false)})
		return err
	})
	waits("archive", func() error { return svc.Archive(ctx, uid, a.ID) })
}
