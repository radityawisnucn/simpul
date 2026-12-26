package account_test

import (
	"context"
	"errors"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

type rowState struct {
	Name, Color, InstitutionName string
	InstitutionCode              *string
	SortOrder                    int32
	IsBudgeted                   bool
	Version                      int64
	UpdatedAt                    time.Time
}

func rowOf(t *testing.T, pool *pgxpool.Pool, id uuid.UUID) rowState {
	t.Helper()
	var r rowState
	err := pool.QueryRow(context.Background(), `SELECT name, color, institution_name, institution_code,
		sort_order, is_budgeted, version, updated_at FROM accounts WHERE id = $1`, id).
		Scan(&r.Name, &r.Color, &r.InstitutionName, &r.InstitutionCode, &r.SortOrder, &r.IsBudgeted, &r.Version, &r.UpdatedAt)
	if err != nil {
		t.Fatalf("rowOf: %v", err)
	}
	return r
}

func TestUpdate_NameColorSort(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	before := rowOf(t, pool, w.ID)

	got, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{
		Version: 0, Name: ptr("  Dana Darurat "), Color: ptr("#00ff00"), SortOrder: ptr(int32(7)),
	})
	if err != nil {
		t.Fatal(err)
	}
	if got.Name != "Dana Darurat" || got.Color != "#00ff00" || got.SortOrder != 7 || got.Version != 1 {
		t.Errorf("unexpected account %+v", got)
	}
	if got.InstitutionName != "BCA" || got.InstitutionCode == nil || *got.InstitutionCode != "jago" ||
		got.IsBudgeted != before.IsBudgeted || got.Type != "BANK" || got.Currency != "IDR" {
		t.Errorf("untouched fields changed: %+v", got)
	}
	after := rowOf(t, pool, w.ID)
	if !after.UpdatedAt.After(before.UpdatedAt) || after.Version != 1 {
		t.Errorf("updated_at %v -> %v, version %d", before.UpdatedAt, after.UpdatedAt, after.Version)
	}

	t.Run("collects all errors", func(t *testing.T) {
		_, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{
			Version: 1, Name: ptr(" "), Color: ptr("red"), InstitutionName: ptr(strings.Repeat("a", 61)),
			InstitutionCode: ptr("  "),
		})
		wantFields(t, err,
			auth.FieldError{Field: "name", Code: "REQUIRED"},
			auth.FieldError{Field: "color", Code: "INVALID"},
			auth.FieldError{Field: "institutionName", Code: "TOO_LONG"},
			auth.FieldError{Field: "institutionCode", Code: "INVALID"},
		)
		if rowOf(t, pool, w.ID).Version != 1 {
			t.Error("a rejected update changed the row")
		}
	})
}

func TestUpdate_VersionConflict(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")

	if _, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 0, Name: ptr("Satu")}); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 0, Name: ptr("Dua")}); !errors.Is(err, account.ErrVersionConflict) {
		t.Fatalf("stale version: %v", err)
	}
	if r := rowOf(t, pool, w.ID); r.Name != "Satu" || r.Version != 1 {
		t.Errorf("row changed by a stale update: %+v", r)
	}

	// Two writers with the same version: exactly one wins. The barrier makes them overlap.
	start := make(chan struct{})
	var wg sync.WaitGroup
	errs := make([]error, 2)
	for i := range errs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			<-start
			_, errs[i] = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 1, SortOrder: ptr(int32(i + 1))})
		}()
	}
	close(start)
	wg.Wait()
	var ok, conflict int
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, account.ErrVersionConflict):
			conflict++
		default:
			t.Errorf("unexpected error: %v", err)
		}
	}
	if ok != 1 || conflict != 1 {
		t.Errorf("ok=%d conflict=%d, want 1 and 1", ok, conflict)
	}
	if v := rowOf(t, pool, w.ID).Version; v != 2 {
		t.Errorf("version = %d, want 2", v)
	}
}

func TestUpdate_ForeignIs404(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	owner := newUser(t, pool, false, "IDR")
	other := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, owner, "Tabungan", "BCA", "IDR")

	if _, err := svc.Update(ctx, other, w.ID, account.UpdateInput{Version: 0, Name: ptr("Dicuri")}); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("foreign id: %v", err)
	}
	if _, err := svc.Update(ctx, owner, uuid.New(), account.UpdateInput{Version: 0, Name: ptr("x")}); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("unknown id: %v", err)
	}
	if r := rowOf(t, pool, w.ID); r.Name != "Tabungan" || r.Version != 0 {
		t.Errorf("foreign row changed: %+v", r)
	}
}

func TestUpdate_NameTaken(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	b := mustWallet(t, svc, uid, "Belanja", "BCA", "IDR")

	if _, err := svc.Update(ctx, uid, b.ID, account.UpdateInput{Version: 0, Name: ptr("tabungan")}); !errors.Is(err, account.ErrNameTaken) {
		t.Fatalf("wallet rename: %v", err)
	}
	if r := rowOf(t, pool, b.ID); r.Name != "Belanja" || r.Version != 0 {
		t.Errorf("row changed on a failed update: %+v", r)
	}
	// The same name at another institution is fine.
	if _, err := svc.Update(ctx, uid, b.ID, account.UpdateInput{Version: 0, Name: ptr("Tabungan"), InstitutionName: ptr("Mandiri")}); err != nil {
		t.Fatalf("other institution: %v", err)
	}

	mustPocket(t, svc, uid, b.ID, "Liburan")
	p2 := mustPocket(t, svc, uid, b.ID, "Hobi")
	if _, err := svc.Update(ctx, uid, p2.ID, account.UpdateInput{Version: 0, Name: ptr("liburan")}); !errors.Is(err, account.ErrNameTaken) {
		t.Fatalf("pocket rename: %v", err)
	}
}

func TestUpdate_ArchivedRejected(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	sql(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, w.ID)

	_, err := svc.Update(context.Background(), uid, w.ID, account.UpdateInput{Version: 0, Name: ptr("Baru")})
	if !errors.Is(err, account.ErrArchived) {
		t.Fatalf("archived: %v", err)
	}
	if r := rowOf(t, pool, w.ID); r.Name != "Tabungan" || r.Version != 0 {
		t.Errorf("archived row changed: %+v", r)
	}
}

func TestUpdate_InstitutionCascadesToPockets(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	p1 := mustPocket(t, svc, uid, w.ID, "Liburan")
	p2 := mustPocket(t, svc, uid, w.ID, "Hobi")
	ids := []uuid.UUID{w.ID, p1.ID, p2.ID}

	got, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{
		Version: 0, InstitutionName: ptr(" Mandiri "), InstitutionCode: ptr("mandiri"),
	})
	if err != nil {
		t.Fatal(err)
	}
	if got.InstitutionName != "Mandiri" || got.InstitutionCode == nil || *got.InstitutionCode != "mandiri" {
		t.Errorf("wallet institution: %+v", got)
	}
	for _, p := range got.Pockets {
		if p.InstitutionName != "Mandiri" || p.InstitutionCode == nil || *p.InstitutionCode != "mandiri" {
			t.Errorf("returned pocket institution: %+v", p)
		}
	}
	for _, id := range ids {
		r := rowOf(t, pool, id)
		if r.InstitutionName != "Mandiri" || r.InstitutionCode == nil || *r.InstitutionCode != "mandiri" {
			t.Errorf("row %s: %+v", id, r)
		}
	}

	// A name without a code clears the code.
	if _, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 1, InstitutionName: ptr("Jago")}); err != nil {
		t.Fatal(err)
	}
	for _, id := range ids {
		r := rowOf(t, pool, id)
		if r.InstitutionName != "Jago" || r.InstitutionCode != nil {
			t.Errorf("row %s after clearing the code: %+v", id, r)
		}
	}

	_, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 2, InstitutionCode: ptr("jago")})
	wantFields(t, err, auth.FieldError{Field: "institutionName", Code: "REQUIRED"})
	if r := rowOf(t, pool, w.ID); r.InstitutionCode != nil || r.Version != 2 {
		t.Errorf("rejected update changed the row: %+v", r)
	}
}

func TestUpdate_PocketOnlyBasics(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	p := mustPocket(t, svc, uid, w.ID, "Liburan")

	_, err := svc.Update(ctx, uid, p.ID, account.UpdateInput{
		Version: 0, InstitutionName: ptr("Mandiri"), InstitutionCode: ptr("mandiri"), IsBudgeted: ptr(true),
	})
	wantFields(t, err,
		auth.FieldError{Field: "institutionName", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "institutionCode", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "isBudgeted", Code: "NOT_ALLOWED"},
	)
	// A code alone gets NOT_ALLOWED too, not the Wallet-only REQUIRED on the name.
	_, err = svc.Update(ctx, uid, p.ID, account.UpdateInput{Version: 0, InstitutionCode: ptr("mandiri")})
	wantFields(t, err, auth.FieldError{Field: "institutionCode", Code: "NOT_ALLOWED"})
	if r := rowOf(t, pool, p.ID); r.Version != 0 || r.InstitutionName != "BCA" {
		t.Errorf("pocket changed by a rejected update: %+v", r)
	}

	got, err := svc.Update(ctx, uid, p.ID, account.UpdateInput{
		Version: 0, Name: ptr("Piknik"), Color: ptr("#112233"), SortOrder: ptr(int32(3)),
	})
	if err != nil {
		t.Fatal(err)
	}
	if got.Name != "Piknik" || got.Color != "#112233" || got.SortOrder != 3 || got.Version != 1 || got.ParentID == nil {
		t.Errorf("unexpected pocket %+v", got)
	}
}

func TestUpdate_BudgetedToggle(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w, err := svc.Create(ctx, uid, walletInput("Tabungan"))
	if err != nil {
		t.Fatal(err)
	}
	p1 := mustPocket(t, svc, uid, w.ID, "Liburan")
	p2 := mustPocket(t, svc, uid, w.ID, "Hobi")
	ids := []uuid.UUID{w.ID, p1.ID, p2.ID}
	budgeted := func(want bool) {
		t.Helper()
		for _, id := range ids {
			if got := rowOf(t, pool, id).IsBudgeted; got != want {
				t.Errorf("row %s is_budgeted = %v, want %v", id, got, want)
			}
		}
	}

	got, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 0, IsBudgeted: ptr(false)})
	if err != nil || got.IsBudgeted || got.Version != 1 {
		t.Fatalf("turn off: %+v %v", got, err)
	}
	budgeted(false)
	for _, p := range got.Pockets {
		if p.IsBudgeted {
			t.Errorf("returned pocket still budgeted: %+v", p)
		}
	}
	got, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 1, IsBudgeted: ptr(true)})
	if err != nil || !got.IsBudgeted || got.Version != 2 {
		t.Fatalf("turn on: %+v %v", got, err)
	}
	budgeted(true)

	// Same value: nothing changes except the version.
	got, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 2, IsBudgeted: ptr(true)})
	if err != nil || !got.IsBudgeted || got.Version != 3 {
		t.Fatalf("same value: %+v %v", got, err)
	}
	budgeted(true)

	// A Pocket with money blocks the change; the same value still passes.
	sql(t, pool, `UPDATE accounts SET balance_minor = 1 WHERE id = $1`, p1.ID)
	if _, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 3, IsBudgeted: ptr(false)}); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Fatalf("not empty: %v", err)
	}
	budgeted(true)
	if v := rowOf(t, pool, w.ID).Version; v != 3 {
		t.Errorf("version = %d after a rejected toggle, want 3", v)
	}
	if _, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 3, IsBudgeted: ptr(true)}); err != nil {
		t.Fatalf("same value with a balance: %v", err)
	}

	// A foreign-currency Wallet cannot become budgeted.
	usd := mustWallet(t, svc, uid, "Dollar", "BCA", "USD")
	if _, err := svc.Update(ctx, uid, usd.ID, account.UpdateInput{Version: 0, IsBudgeted: ptr(true)}); !errors.Is(err, account.ErrCurrencyMismatch) {
		t.Fatalf("currency: %v", err)
	}
	if r := rowOf(t, pool, usd.ID); r.IsBudgeted || r.Version != 0 {
		t.Errorf("usd wallet changed: %+v", r)
	}
}

// Deterministic guard for the tree lock: Update must wait for a lock on a Pocket row even when it
// only edits the Wallet, because the budgeted and institution rules read the whole tree. Without
// LockAccountTree the Wallet UPDATE would not touch the locked Pocket and would return at once.
func TestUpdate_WaitsForTreeLock(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	p := mustPocket(t, svc, uid, w.ID, "Liburan")

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer tx.Rollback(ctx) //nolint:errcheck
	if _, err := tx.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, p.ID); err != nil {
		t.Fatal(err)
	}

	done := make(chan error, 1)
	go func() {
		_, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 0, Name: ptr("Baru")})
		done <- err
	}()
	select {
	case err := <-done:
		t.Fatalf("Update returned while a Pocket row was locked: %v", err)
	case <-time.After(200 * time.Millisecond):
	}

	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	select {
	case err := <-done:
		if err != nil {
			t.Errorf("Update after unlock: %v", err)
		}
	case <-time.After(5 * time.Second):
		t.Error("Update did not complete after the lock was released")
	}
}

func TestUpdate_CardDesign(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := mustWallet(t, svc, uid, "Tabungan", "BCA", "IDR")
	if w.CardDesign != nil {
		t.Fatalf("a new Wallet has a design: %v", *w.CardDesign)
	}

	got, err := svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 0, CardDesign: ptr("bca-kk-visa-black")})
	if err != nil {
		t.Fatal(err)
	}
	if got.CardDesign == nil || *got.CardDesign != "bca-kk-visa-black" {
		t.Fatalf("design = %v", got.CardDesign)
	}
	got, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 1, Name: ptr("Gaji")})
	if err != nil || got.CardDesign == nil {
		t.Fatalf("a rename dropped the design: %v %v", got.CardDesign, err)
	}
	// Empty goes back to the default.
	got, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 2, CardDesign: ptr("")})
	if err != nil || got.CardDesign != nil {
		t.Fatalf("cleared design = %v, err %v", got.CardDesign, err)
	}
	_, err = svc.Update(ctx, uid, w.ID, account.UpdateInput{Version: 3, CardDesign: ptr("../Logo.png")})
	wantFields(t, err, auth.FieldError{Field: "cardDesign", Code: "INVALID"})

	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}
	_, err = svc.Update(ctx, uid, p.ID, account.UpdateInput{Version: 0, CardDesign: ptr("bca-kk-amex")})
	wantFields(t, err, auth.FieldError{Field: "cardDesign", Code: "NOT_ALLOWED"})
}
