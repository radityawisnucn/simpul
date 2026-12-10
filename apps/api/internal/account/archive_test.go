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

func archivedAndVersion(t *testing.T, pool *pgxpool.Pool, id uuid.UUID) (bool, int64) {
	t.Helper()
	var archived bool
	var version int64
	err := pool.QueryRow(context.Background(), `SELECT is_archived, version FROM accounts WHERE id = $1`, id).Scan(&archived, &version)
	if err != nil {
		t.Fatalf("archivedAndVersion: %v", err)
	}
	return archived, version
}

func wantActive(t *testing.T, pool *pgxpool.Pool, ids ...uuid.UUID) {
	t.Helper()
	for _, id := range ids {
		if archived, version := archivedAndVersion(t, pool, id); archived || version != 0 {
			t.Errorf("account %s changed: archived=%v version=%d", id, archived, version)
		}
	}
}

func TestArchive_ZeroBalance(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
	p1 := mustPocket(t, svc, uid, w.ID, "Liburan")
	p2 := mustPocket(t, svc, uid, w.ID, "Darurat")

	if err := svc.Archive(ctx, uid, w.ID); err != nil {
		t.Fatal(err)
	}
	for _, id := range []uuid.UUID{w.ID, p1.ID, p2.ID} {
		if archived, version := archivedAndVersion(t, pool, id); !archived || version != 1 {
			t.Errorf("account %s: archived=%v version=%d, want true and 1", id, archived, version)
		}
		got, err := svc.Get(ctx, uid, id)
		if err != nil || !got.IsArchived {
			t.Errorf("Get %s: %+v %v", id, got, err)
		}
	}

	l, err := svc.List(ctx, uid, false)
	if err != nil || len(l.Groups) != 0 {
		t.Errorf("List hides archived: %+v %v", l.Groups, err)
	}
	l, err = svc.List(ctx, uid, true)
	if err != nil || len(l.Groups) != 1 || len(l.Groups[0].Accounts) != 1 || len(l.Groups[0].Accounts[0].Pockets) != 2 {
		t.Errorf("List includeArchived: %+v %v", l.Groups, err)
	}
}

func TestArchive_NotEmpty(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")

	w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
	p := mustPocket(t, svc, uid, w.ID, "Liburan")
	q := mustPocket(t, svc, uid, w.ID, "Darurat")
	sql(t, pool, `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, p.ID)
	if err := svc.Archive(ctx, uid, w.ID); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Fatalf("pocket at 100: err = %v, want ErrAccountNotEmpty", err)
	}
	wantActive(t, pool, w.ID, p.ID, q.ID)

	alone := mustWallet(t, svc, uid, "Sendiri", "Mandiri", "IDR")
	sql(t, pool, `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, alone.ID)
	if err := svc.Archive(ctx, uid, alone.ID); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Fatalf("wallet at 100: err = %v, want ErrAccountNotEmpty", err)
	}
	wantActive(t, pool, alone.ID)
}

func TestArchive_PocketOnly(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
	p := mustPocket(t, svc, uid, w.ID, "Liburan")
	sibling := mustPocket(t, svc, uid, w.ID, "Darurat")

	if err := svc.Archive(ctx, uid, p.ID); err != nil {
		t.Fatal(err)
	}
	if archived, version := archivedAndVersion(t, pool, p.ID); !archived || version != 1 {
		t.Errorf("pocket: archived=%v version=%d", archived, version)
	}
	wantActive(t, pool, w.ID, sibling.ID)
}

func TestArchive_Twice(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
	if err := svc.Archive(ctx, uid, w.ID); err != nil {
		t.Fatal(err)
	}
	if err := svc.Archive(ctx, uid, w.ID); !errors.Is(err, account.ErrArchived) {
		t.Fatalf("second archive: err = %v, want ErrArchived", err)
	}
	if _, version := archivedAndVersion(t, pool, w.ID); version != 1 {
		t.Errorf("version = %d, want 1", version)
	}
}

func TestArchive_ForeignIs404(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	owner := newUser(t, pool, false, "IDR")
	other := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, owner, "Utama", "BCA", "IDR")
	p := mustPocket(t, svc, owner, w.ID, "Liburan")

	if err := svc.Archive(ctx, other, w.ID); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("foreign: err = %v, want ErrNotFound", err)
	}
	if err := svc.Archive(ctx, owner, uuid.New()); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("unknown: err = %v, want ErrNotFound", err)
	}
	wantActive(t, pool, w.ID, p.ID)
}

// The other tx holds FOR UPDATE on the account row, so only Archive's own tree lock can make it wait;
// without that lock it would read a stale zero balance and hit the CHECK constraint instead.
// The commit sub-case (ErrAccountNotEmpty instead of a raw 23514) is the real guard for the lock; the 200 ms wait
// assertion alone would also hold without it.
func TestArchive_WaitsForRowLock(t *testing.T) {
	for _, tc := range []struct {
		name   string
		commit bool
	}{{"commit makes it non-empty", true}, {"rollback lets it archive", false}} {
		t.Run(tc.name, func(t *testing.T) {
			svc, pool := setup(t)
			ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
			defer cancel()
			uid := newUser(t, pool, false, "IDR")
			w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
			p := mustPocket(t, svc, uid, w.ID, "Liburan")

			tx, err := pool.Begin(ctx)
			if err != nil {
				t.Fatal(err)
			}
			defer tx.Rollback(ctx) //nolint:errcheck
			if _, err := tx.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, w.ID); err != nil {
				t.Fatal(err)
			}
			if _, err := tx.Exec(ctx, `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, w.ID); err != nil {
				t.Fatal(err)
			}

			done := make(chan error, 1)
			go func() { done <- svc.Archive(ctx, uid, w.ID) }()
			select {
			case err := <-done:
				t.Fatalf("Archive returned while the account row was locked: %v", err)
			case <-time.After(200 * time.Millisecond):
			}

			if tc.commit {
				err = tx.Commit(ctx)
			} else {
				err = tx.Rollback(ctx)
			}
			if err != nil {
				t.Fatal(err)
			}

			select {
			case err := <-done:
				if tc.commit {
					if !errors.Is(err, account.ErrAccountNotEmpty) {
						t.Fatalf("Archive after commit: err = %v, want ErrAccountNotEmpty", err)
					}
					wantActive(t, pool, p.ID)
					if archived, _ := archivedAndVersion(t, pool, w.ID); archived {
						t.Error("account archived despite its balance")
					}
				} else {
					if err != nil {
						t.Fatalf("Archive after rollback: %v", err)
					}
					for _, id := range []uuid.UUID{w.ID, p.ID} {
						if archived, _ := archivedAndVersion(t, pool, id); !archived {
							t.Errorf("account %s not archived", id)
						}
					}
				}
			case <-time.After(5 * time.Second):
				t.Fatal("Archive did not complete after the lock was released")
			}
		})
	}
}

func TestArchive_FreesTheName(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")
	if err := svc.Archive(ctx, uid, w.ID); err != nil {
		t.Fatal(err)
	}
	again, err := svc.Create(ctx, uid, walletInput("Utama"))
	if err != nil {
		t.Fatalf("recreate after archive: %v", err)
	}
	if again.ID == w.ID || again.IsArchived {
		t.Errorf("unexpected account %+v", again)
	}
}
