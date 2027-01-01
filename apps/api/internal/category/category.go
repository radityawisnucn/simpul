// Package category reads the system categories and checks a category against a journal or Budget type (BR-10).
package category

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type Category struct {
	ID         uuid.UUID
	Code, Type string // Type is INCOME or EXPENSE
	Icon       string
	Parent     string // code of the category it is part of; empty for a whole one
}

type Service struct{ pool *pgxpool.Pool }

func NewService(pool *pgxpool.Pool) *Service { return &Service{pool: pool} }

// List returns every category, EXPENSE first, in display order, each followed by its parts.
func (s *Service) List(ctx context.Context) ([]Category, error) {
	rows, err := store.New(s.pool).ListCategories(ctx)
	if err != nil {
		return nil, fmt.Errorf("category: list: %w", err)
	}
	out := make([]Category, len(rows))
	for i, r := range rows {
		out[i] = Category{ID: r.ID, Code: r.Code, Type: r.Type, Icon: r.Icon, Parent: r.ParentCode}
	}
	return out, nil
}

// Check is the one place BR-10 is enforced: id, when set, must name a category of type typ
// (INCOME or EXPENSE). The error is a field error on field: UNKNOWN or WRONG_TYPE.
func Check(ctx context.Context, q *store.Queries, id *uuid.UUID, typ, field string) error {
	if id == nil {
		return nil
	}
	c, err := q.GetCategory(ctx, *id)
	code := ""
	switch {
	case errors.Is(err, pgx.ErrNoRows):
		code = "UNKNOWN"
	case err != nil:
		return fmt.Errorf("get category: %w", err)
	case c.Type != typ:
		code = "WRONG_TYPE"
	}
	if code != "" {
		return &auth.ValidationError{Fields: []auth.FieldError{{Field: field, Code: code}}}
	}
	return nil
}
