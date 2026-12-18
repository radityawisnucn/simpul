package envelope_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
)

func categoryOf(t *testing.T, pool *pgxpool.Pool, code string) *uuid.UUID {
	t.Helper()
	var id uuid.UUID
	if err := pool.QueryRow(context.Background(), `SELECT id FROM categories WHERE code = $1`, code).Scan(&id); err != nil {
		t.Fatal(err)
	}
	return &id
}

func wantCategoryError(t *testing.T, err error, field, code string) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field != field || ve.Fields[0].Code != code {
		t.Fatalf("err = %v, want %s %s", err, field, code)
	}
}

// BR-10: a Budget's default category is an EXPENSE category.
func TestDefaultCategory_CreateAndUpdate(t *testing.T) {
	s, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false)
	food, salary := categoryOf(t, pool, "food_drinks"), categoryOf(t, pool, "salary")

	in := limitInput("Makan")
	in.DefaultCategoryID = food
	e := mustCreate(t, s, uid, in)
	if e.DefaultCategoryID == nil || *e.DefaultCategoryID != *food {
		t.Fatalf("created default = %v", e.DefaultCategoryID)
	}
	if got, err := s.Get(ctx, uid, e.ID); err != nil || got.DefaultCategoryID == nil || *got.DefaultCategoryID != *food {
		t.Errorf("read back %v %v", got.DefaultCategoryID, err)
	}

	bad := limitInput("Gaji")
	bad.DefaultCategoryID = salary
	_, err := s.Create(ctx, uid, bad)
	wantCategoryError(t, err, "defaultCategoryId", "WRONG_TYPE")
	unknown := uuid.New()
	bad.DefaultCategoryID = &unknown
	_, err = s.Create(ctx, uid, bad)
	wantCategoryError(t, err, "defaultCategoryId", "UNKNOWN")

	transport := categoryOf(t, pool, "transport")
	e, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, SetDefaultCategory: true, DefaultCategoryID: transport})
	if err != nil || *e.DefaultCategoryID != *transport {
		t.Fatalf("update default: %v %v", e.DefaultCategoryID, err)
	}
	// Another field leaves it alone; a refused one leaves it too.
	e, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, Name: ptr("Makan siang")})
	if err != nil || *e.DefaultCategoryID != *transport {
		t.Fatalf("rename kept default: %v %v", e.DefaultCategoryID, err)
	}
	_, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, SetDefaultCategory: true, DefaultCategoryID: salary})
	wantCategoryError(t, err, "defaultCategoryId", "WRONG_TYPE")
	e, err = s.Update(ctx, uid, e.ID, envelope.UpdateInput{Version: e.Version, SetDefaultCategory: true})
	if err != nil || e.DefaultCategoryID != nil {
		t.Fatalf("clear default: %v %v", e.DefaultCategoryID, err)
	}
}

func TestDefaultCategory_FreeFundsHasNone(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false)
	ff := freeFunds(t, s, uid)
	_, err := s.Update(context.Background(), uid, ff.ID, envelope.UpdateInput{Version: ff.Version, SetDefaultCategory: true, DefaultCategoryID: categoryOf(t, pool, "food_drinks")})
	if !errors.Is(err, envelope.ErrSystem) {
		t.Errorf("err = %v, want ErrSystem", err)
	}
}
