package envelope_test

import (
	"context"
	"errors"
	"fmt"
	"math"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func setup(t *testing.T) (*envelope.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return envelope.NewService(pool, time.Now), pool
}

func newUser(t *testing.T, pool *pgxpool.Pool, demo bool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	var expires *time.Time
	if demo {
		at := time.Now().Add(time.Hour)
		expires = &at
	}
	err := pool.QueryRow(context.Background(), `INSERT INTO users
		(email, password_hash, display_name, is_demo, demo_expires_at, is_onboarded, income_frequency)
		VALUES ($1, 'x', 'User', $2, $3, true, 'DAILY') RETURNING id`,
		fmt.Sprintf("u%s@example.com", uuid.NewString()), demo, expires).Scan(&id)
	if err != nil {
		t.Fatalf("newUser: %v", err)
	}
	return id
}

func ptr[T any](v T) *T { return &v }

func limitInput(name string) envelope.CreateInput {
	return envelope.CreateInput{Name: name, Kind: "NEEDS", Period: "MONTHLY", LimitMinor: ptr(int64(1_800_000))}
}

func mustCreate(t *testing.T, s *envelope.Service, uid uuid.UUID, in envelope.CreateInput) envelope.Envelope {
	t.Helper()
	e, err := s.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatalf("create %q: %v", in.Name, err)
	}
	return e
}

func freeFunds(t *testing.T, s *envelope.Service, uid uuid.UUID) envelope.Envelope {
	t.Helper()
	l, err := s.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if len(l.Items) == 0 || !l.Items[0].IsSystem {
		t.Fatalf("Free Funds is not first: %+v", l.Items)
	}
	return l.Items[0]
}

// cell puts money in (account, envelope) the way the ledger will from TKT-10.
func cell(t *testing.T, pool *pgxpool.Pool, uid, accountID, envelopeID uuid.UUID, minor int64) {
	t.Helper()
	_, err := pool.Exec(context.Background(), `INSERT INTO account_envelope_balances
		(account_id, envelope_id, user_id, balance_minor) VALUES ($1, $2, $3, $4)`,
		accountID, envelopeID, uid, minor)
	if err != nil {
		t.Fatalf("cell: %v", err)
	}
}

func wallet(t *testing.T, pool *pgxpool.Pool, uid uuid.UUID, name string) uuid.UUID {
	t.Helper()
	a, err := account.NewService(pool).Create(context.Background(), uid, account.CreateInput{
		Name: name, Type: "BANK", InstitutionName: "BCA", Currency: "IDR", IsBudgeted: ptr(true),
	})
	if err != nil {
		t.Fatalf("wallet: %v", err)
	}
	return a.ID
}

func wantFields(t *testing.T, err error, want ...auth.FieldError) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("want ValidationError, got %v", err)
	}
	if fmt.Sprint(ve.Fields) != fmt.Sprint(want) {
		t.Errorf("fields = %+v, want %+v", ve.Fields, want)
	}
}

func TestList_NewUserHasOnlyFreeFunds(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)

	ff := freeFunds(t, s, uid)
	if ff.Name != "Dana Bebas" || ff.Kind != nil || ff.Total != (account.Money{Currency: "IDR"}) {
		t.Errorf("Free Funds = %+v", ff)
	}
}

// The three Budget types of ADR-0018 all fit the schema.
func TestCreate_LimitBillAndSaving(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)

	limit := mustCreate(t, s, uid, limitInput("  Makan "))
	if limit.Name != "Makan" || limit.Period != "MONTHLY" || *limit.LimitMinor != 1_800_000 ||
		limit.Icon != envelope.DefaultIcon || limit.Color != envelope.DefaultColor {
		t.Errorf("limit = %+v", limit)
	}
	bill := mustCreate(t, s, uid, envelope.CreateInput{Name: "Internet", Kind: "NEEDS"})
	if bill.Period != "NONE" || bill.LimitMinor != nil {
		t.Errorf("bill = %+v", bill)
	}
	date := time.Date(2027, 12, 1, 0, 0, 0, 0, time.UTC)
	saving := mustCreate(t, s, uid, envelope.CreateInput{
		Name: "Liburan", Kind: "SAVINGS", TargetMinor: ptr(int64(8_000_000)), TargetDate: &date,
	})
	if *saving.TargetMinor != 8_000_000 || !saving.TargetDate.Equal(date) {
		t.Errorf("saving = %+v", saving)
	}
}

func TestCreate_Validation(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	date := time.Now()

	for name, tc := range map[string]struct {
		in   envelope.CreateInput
		want []auth.FieldError
	}{
		"empty":                {envelope.CreateInput{}, []auth.FieldError{{Field: "name", Code: "REQUIRED"}, {Field: "kind", Code: "REQUIRED"}}},
		"period without limit": {envelope.CreateInput{Name: "a", Kind: "WANTS", Period: "DAILY"}, []auth.FieldError{{Field: "budgetLimitMinor", Code: "REQUIRED"}}},
		"limit without period": {envelope.CreateInput{Name: "a", Kind: "WANTS", LimitMinor: ptr(int64(1))}, []auth.FieldError{{Field: "budgetLimitMinor", Code: "NOT_ALLOWED"}}},
		"zero limit":           {envelope.CreateInput{Name: "a", Kind: "WANTS", Period: "DAILY", LimitMinor: ptr(int64(0))}, []auth.FieldError{{Field: "budgetLimitMinor", Code: "INVALID"}}},
		"target on needs":      {envelope.CreateInput{Name: "a", Kind: "NEEDS", TargetMinor: ptr(int64(1))}, []auth.FieldError{{Field: "targetMinor", Code: "NOT_ALLOWED"}}},
		"date without target":  {envelope.CreateInput{Name: "a", Kind: "SAVINGS", TargetDate: &date}, []auth.FieldError{{Field: "targetDate", Code: "NOT_ALLOWED"}}},
	} {
		t.Run(name, func(t *testing.T) {
			_, err := s.Create(context.Background(), uid, tc.in)
			wantFields(t, err, tc.want...)
		})
	}
}

// BR-53.
func TestGoalParts(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	trip := []envelope.GoalPart{{Name: "Tiket", AmountMinor: 60}, {Name: "Hotel", AmountMinor: 40}}
	e := mustCreate(t, s, uid, envelope.CreateInput{
		Name: "Bali", Kind: "SAVINGS", TargetMinor: ptr(int64(100)), TargetParts: []envelope.GoalPart{{Name: "  Tiket ", AmountMinor: 60}, trip[1]},
	})
	if !slices.Equal(e.TargetParts, trip) {
		t.Fatalf("created parts = %+v", e.TargetParts)
	}
	got, err := s.Get(ctx, uid, e.ID)
	if err != nil || !slices.Equal(got.TargetParts, trip) {
		t.Fatalf("read parts = %+v, %v", got.TargetParts, err)
	}

	update := func(in envelope.UpdateInput) (envelope.Envelope, error) {
		in.Version = e.Version
		return s.Update(ctx, uid, e.ID, in)
	}
	_, err = update(envelope.UpdateInput{TargetMinor: ptr(int64(99))})
	wantFields(t, err, auth.FieldError{Field: "targetParts", Code: "INVALID"})

	if e, err = update(envelope.UpdateInput{Name: ptr("Bali 2027")}); err != nil || len(e.TargetParts) != 2 {
		t.Fatalf("a rename keeps the parts: %+v, %v", e, err)
	}
	more := append(slices.Clone(trip), envelope.GoalPart{Name: "Jajan", AmountMinor: 50})
	if e, err = update(envelope.UpdateInput{TargetMinor: ptr(int64(150)), TargetParts: &more}); err != nil || !slices.Equal(e.TargetParts, more) {
		t.Fatalf("a higher target with more parts: %+v, %v", e, err)
	}
	if e, err = update(envelope.UpdateInput{TargetParts: &[]envelope.GoalPart{}}); err != nil || len(e.TargetParts) != 0 || *e.TargetMinor != 150 {
		t.Fatalf("no parts: %+v, %v", e, err)
	}
	for name, in := range map[string]envelope.UpdateInput{
		"target removed": {TargetMinor: ptr(int64(0))},
		"kind changed":   {Kind: ptr("WANTS")},
	} {
		goal := mustCreate(t, s, uid, envelope.CreateInput{Name: name, Kind: "SAVINGS", TargetMinor: ptr(int64(100)), TargetParts: trip})
		in.Version = goal.Version
		if goal, err = s.Update(ctx, uid, goal.ID, in); err != nil || len(goal.TargetParts) != 0 {
			t.Errorf("%s: %+v, %v", name, goal, err)
		}
	}
}

func TestGoalParts_Validation(t *testing.T) {
	part := func(name string, minor int64) envelope.GoalPart {
		return envelope.GoalPart{Name: name, AmountMinor: minor}
	}
	many := make([]envelope.GoalPart, 21)
	for i := range many {
		many[i] = part("a", 1)
	}
	for name, tc := range map[string]struct {
		target *int64
		parts  []envelope.GoalPart
		want   auth.FieldError
	}{
		"no target":     {nil, []envelope.GoalPart{part("a", 1)}, auth.FieldError{Field: "targetParts", Code: "NOT_ALLOWED"}},
		"over":          {ptr(int64(10)), []envelope.GoalPart{part("a", 6), part("b", 5)}, auth.FieldError{Field: "targetParts", Code: "INVALID"}},
		"no overflow":   {ptr(int64(10)), []envelope.GoalPart{part("a", math.MaxInt64), part("b", math.MaxInt64)}, auth.FieldError{Field: "targetParts[0].amountMinor", Code: "INVALID"}},
		"too many":      {ptr(int64(100)), many, auth.FieldError{Field: "targetParts", Code: "TOO_LONG"}},
		"no name":       {ptr(int64(10)), []envelope.GoalPart{part(" ", 1)}, auth.FieldError{Field: "targetParts[0].name", Code: "REQUIRED"}},
		"long name":     {ptr(int64(10)), []envelope.GoalPart{part(strings.Repeat("x", 41), 1)}, auth.FieldError{Field: "targetParts[0].name", Code: "TOO_LONG"}},
		"nothing to it": {ptr(int64(10)), []envelope.GoalPart{part("a", 0)}, auth.FieldError{Field: "targetParts[0].amountMinor", Code: "INVALID"}},
	} {
		t.Run(name, func(t *testing.T) {
			_, err := envelope.ValidateCreate(envelope.CreateInput{Name: "x", Kind: "SAVINGS", TargetMinor: tc.target, TargetParts: tc.parts})
			var ve *auth.ValidationError
			if !errors.As(err, &ve) || !slices.Contains(ve.Fields, tc.want) {
				t.Errorf("err = %+v, want %+v", err, tc.want)
			}
		})
	}
}

func TestCreate_NameIsUniqueWhateverTheCase(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	mustCreate(t, s, uid, limitInput("Makan"))

	for _, name := range []string{"makan", "dana bebas"} {
		if _, err := s.Create(context.Background(), uid, limitInput(name)); !errors.Is(err, envelope.ErrNameTaken) {
			t.Errorf("%q: err = %v, want ErrNameTaken", name, err)
		}
	}
}

// BR-41: Free Funds does not count, and two requests at once cannot both take the last place.
func TestCreate_Limit(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, true)
	for i := range envelope.LimitDemo - 1 {
		mustCreate(t, s, uid, limitInput(fmt.Sprintf("b%d", i)))
	}

	var wg sync.WaitGroup
	errs := make(chan error, 2)
	for _, name := range []string{"x", "y"} {
		wg.Go(func() {
			_, err := s.Create(context.Background(), uid, limitInput(name))
			errs <- err
		})
	}
	wg.Wait()
	close(errs)

	var ok, full int
	for err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, envelope.ErrLimitReached):
			full++
		default:
			t.Errorf("unexpected %v", err)
		}
	}
	if ok != 1 || full != 1 {
		t.Errorf("created %d, refused %d; want 1 and 1", ok, full)
	}
}

// BR-26: the total is the sum of the cells in budgeted, active accounts.
func TestTotalsAndCells(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	makan := mustCreate(t, s, uid, limitInput("Makan"))
	a, b, old := wallet(t, pool, uid, "a"), wallet(t, pool, uid, "b"), wallet(t, pool, uid, "old")
	cell(t, pool, uid, a, makan.ID, 700_000)
	cell(t, pool, uid, b, makan.ID, -200_000)
	cell(t, pool, uid, old, makan.ID, 999)
	if _, err := pool.Exec(ctx, `UPDATE accounts SET is_archived = true WHERE id = $1`, old); err != nil {
		t.Fatal(err)
	}

	l, err := s.List(ctx, uid, false)
	if err != nil {
		t.Fatal(err)
	}
	got := l.Items[1]
	if got.Total.AmountMinor != 500_000 || !got.Overspent || got.Cells != nil {
		t.Errorf("list item = %+v", got)
	}
	if l.Total != (account.Money{AmountMinor: 500_000, Currency: "IDR"}) {
		t.Errorf("list total = %+v", l.Total)
	}

	detail, err := s.Get(ctx, uid, makan.ID)
	if err != nil {
		t.Fatal(err)
	}
	if len(detail.Cells) != 2 || detail.Cells[0].AccountID != a || detail.Cells[1].Balance.AmountMinor != -200_000 {
		t.Errorf("cells = %+v", detail.Cells)
	}
}

func TestUpdate(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	date := time.Date(2027, 12, 1, 0, 0, 0, 0, time.UTC)
	e := mustCreate(t, s, uid, envelope.CreateInput{
		Name: "Liburan", Kind: "SAVINGS", TargetMinor: ptr(int64(100)), TargetDate: &date,
	})

	// A new amount keeps the date (FR-ENV-05 lists the two apart).
	e, err := s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, TargetMinor: ptr(int64(200))})
	if err != nil || *e.TargetMinor != 200 || e.TargetDate == nil || !e.TargetDate.Equal(date) {
		t.Fatalf("new target: %+v, %v", e, err)
	}
	// Removing the target takes its date along.
	removed, err := s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, TargetMinor: ptr(int64(0))})
	if err != nil || removed.TargetMinor != nil || removed.TargetDate != nil {
		t.Fatalf("remove target: %+v, %v", removed, err)
	}
	e = removed
	// Leaving SAVINGS drops the target.
	e, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{
		Version: e.Version, Name: ptr("Jajan"), Kind: ptr("WANTS"), Period: ptr("WEEKLY"), LimitMinor: ptr(int64(50)),
	})
	if err != nil || e.Name != "Jajan" || e.TargetMinor != nil || *e.LimitMinor != 50 {
		t.Fatalf("to a limit: %+v, %v", e, err)
	}
	e, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, Period: ptr("NONE")})
	if err != nil || e.LimitMinor != nil || e.Period != "NONE" {
		t.Fatalf("drop limit: %+v, %v", e, err)
	}

	stale := envelope.UpdateInput{Version: e.Version - 1, Name: ptr("x")}
	if _, err := s.Update(ctx, uid, e.ID, stale); !errors.Is(err, envelope.ErrVersionConflict) {
		t.Errorf("stale version: %v", err)
	}
	other := newUser(t, pool, false)
	if _, err := s.Update(ctx, other, e.ID, envelope.UpdateInput{Version: e.Version}); !errors.Is(err, envelope.ErrNotFound) {
		t.Errorf("foreign update: %v", err)
	}
	if _, err := s.Get(ctx, other, e.ID); !errors.Is(err, envelope.ErrNotFound) {
		t.Errorf("foreign get: %v", err)
	}
}

// FR-ENV-01: Free Funds takes a colour or an icon, nothing that changes what it is.
func TestFreeFundsIsFixed(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	ff := freeFunds(t, s, uid)

	for name, in := range map[string]envelope.UpdateInput{
		"rename": {Name: ptr("x")},
		"kind":   {Kind: ptr("NEEDS")},
		"limit":  {Period: ptr("DAILY"), LimitMinor: ptr(int64(1))},
		"target": {TargetMinor: ptr(int64(1))},
	} {
		in.Version = ff.Version
		if _, err := s.Update(ctx, uid, ff.ID, in); !errors.Is(err, envelope.ErrSystem) {
			t.Errorf("%s: %v, want ErrSystem", name, err)
		}
	}
	if err := s.Archive(ctx, uid, ff.ID); !errors.Is(err, envelope.ErrSystem) {
		t.Errorf("archive: %v, want ErrSystem", err)
	}
	got, err := s.Update(ctx, uid, ff.ID, envelope.UpdateInput{Version: ff.Version, Color: ptr("#000000")})
	if err != nil || got.Color != "#000000" {
		t.Errorf("colour: %+v, %v", got, err)
	}
}

// BR-12, TC-API-022: cells that cancel out are still not zero.
func TestArchive(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	e := mustCreate(t, s, uid, limitInput("Makan"))
	a, b := wallet(t, pool, uid, "a"), wallet(t, pool, uid, "b")
	cell(t, pool, uid, a, e.ID, 50_000)
	cell(t, pool, uid, b, e.ID, -50_000)

	if err := s.Archive(ctx, uid, e.ID); !errors.Is(err, envelope.ErrNotEmpty) {
		t.Fatalf("non-zero cells: %v", err)
	}
	if _, err := pool.Exec(ctx, `UPDATE account_envelope_balances SET balance_minor = 0`); err != nil {
		t.Fatal(err)
	}
	if err := s.Archive(ctx, newUser(t, pool, false), e.ID); !errors.Is(err, envelope.ErrNotFound) {
		t.Fatalf("foreign archive: %v", err)
	}
	if err := s.Archive(ctx, uid, e.ID); err != nil {
		t.Fatal(err)
	}
	if err := s.Archive(ctx, uid, e.ID); !errors.Is(err, envelope.ErrArchived) {
		t.Fatalf("twice: %v", err)
	}
	if _, err := s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version + 1}); !errors.Is(err, envelope.ErrArchived) {
		t.Fatalf("update archived: %v", err)
	}
	active, err := s.List(ctx, uid, false)
	if err != nil || len(active.Items) != 1 {
		t.Fatalf("active list: %+v, %v", active.Items, err)
	}
	all, err := s.List(ctx, uid, true)
	if err != nil || len(all.Items) != 2 {
		t.Fatalf("full list: %+v, %v", all.Items, err)
	}
	// The name is free again.
	mustCreate(t, s, uid, limitInput("Makan"))
}

// A posting holds the account lock while it changes a cell; archive must see that change.
// The cell exists already: a new one would be held off by the foreign key alone.
func TestArchive_WaitsForAPostingInFlight(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	e := mustCreate(t, s, uid, limitInput("Makan"))
	a := wallet(t, pool, uid, "a")
	cell(t, pool, uid, a, e.ID, 0)

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, a); err != nil {
		t.Fatal(err)
	}
	if _, err := tx.Exec(ctx, `UPDATE account_envelope_balances SET balance_minor = 1`); err != nil {
		t.Fatal(err)
	}

	done := make(chan error, 1)
	go func() { done <- s.Archive(ctx, uid, e.ID) }()
	select {
	case err := <-done:
		t.Fatalf("archive did not wait for the account lock: %v", err)
	case <-time.After(300 * time.Millisecond):
	}
	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	if err := <-done; !errors.Is(err, envelope.ErrNotEmpty) {
		t.Fatalf("after commit: %v, want ErrNotEmpty", err)
	}
}

// An account created after archive locked the others could still take money: archive must hold
// the user lock that account creation takes.
func TestArchive_WaitsForAnAccountBeingCreated(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	e := mustCreate(t, s, uid, limitInput("Makan"))

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SELECT id FROM users WHERE id = $1 FOR NO KEY UPDATE`, uid); err != nil {
		t.Fatal(err)
	}

	done := make(chan error, 1)
	go func() { done <- s.Archive(ctx, uid, e.ID) }()
	select {
	case err := <-done:
		t.Fatalf("archive did not wait for the user lock: %v", err)
	case <-time.After(300 * time.Millisecond):
	}
	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	if err := <-done; err != nil {
		t.Fatal(err)
	}
}

// A new cell takes a key share lock on its envelope; renaming must not queue behind it.
func TestUpdate_DoesNotBlockNewCells(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ctx := context.Background()
	e := mustCreate(t, s, uid, limitInput("Makan"))

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SELECT id FROM envelopes WHERE id = $1 FOR KEY SHARE`, e.ID); err != nil {
		t.Fatal(err)
	}

	soon, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()
	if _, err := s.Update(soon, uid, e.ID, envelope.UpdateInput{Version: e.Version, Name: ptr("Jajan")}); err != nil {
		t.Fatalf("update waited behind a key share lock: %v", err)
	}
}
