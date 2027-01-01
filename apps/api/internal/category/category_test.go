package category_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func TestList_ExpenseFirstInSeedOrder(t *testing.T) {
	pool := testdb.New(t)
	got, err := category.NewService(pool).List(context.Background())
	if err != nil || len(got) != 89 {
		t.Fatalf("List = %d rows, %v", len(got), err)
	}
	if got[0].Code != "food_drinks" || got[0].Type != "EXPENSE" || got[0].Icon == "" || got[88].Code != "other_income" {
		t.Errorf("order: first %+v, last %+v", got[0], got[88])
	}
	// The parts follow their whole; what is left over closes the expenses.
	if got[1].Code != "food_drinks.eating_out" || got[1].Parent != "food_drinks" || got[0].Parent != "" || got[81].Code != "other_expense" {
		t.Errorf("parts: %+v, %+v", got[1], got[81])
	}
}

// BR-10: the type decides which categories a journal or a Budget default may use.
func TestCheck(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	q := store.New(pool)
	id := func(code string) *uuid.UUID {
		var u uuid.UUID
		if err := pool.QueryRow(ctx, `SELECT id FROM categories WHERE code = $1`, code).Scan(&u); err != nil {
			t.Fatal(err)
		}
		return &u
	}
	unknown := uuid.New()
	for _, tt := range []struct {
		name string
		id   *uuid.UUID
		typ  string
		want string // field error code, empty for none
	}{
		{"absent is fine", nil, "EXPENSE", ""},
		{"expense on expense", id("food_drinks"), "EXPENSE", ""},
		{"income on income", id("salary"), "INCOME", ""},
		{"income category on expense", id("salary"), "EXPENSE", "WRONG_TYPE"},
		{"expense category on income", id("food_drinks"), "INCOME", "WRONG_TYPE"},
		{"unknown id", &unknown, "EXPENSE", "UNKNOWN"},
	} {
		err := category.Check(ctx, q, tt.id, tt.typ, "categoryId")
		if tt.want == "" {
			if err != nil {
				t.Errorf("%s: %v", tt.name, err)
			}
			continue
		}
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field != "categoryId" || ve.Fields[0].Code != tt.want {
			t.Errorf("%s: %v, want categoryId %s", tt.name, err, tt.want)
		}
	}
}
