package auth

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// LimitSpaces counts the main Space too.
	LimitSpaces     = 5
	maxSpaceNameLen = 40
)

// Space is one set of money under a login (ADR-0030). ID is the user id its rows carry.
type Space struct {
	ID          uuid.UUID
	Name        *string // nil for the main Space
	IsOnboarded bool
}

func toSpace(u store.User) Space {
	return Space{ID: u.ID, Name: u.SpaceName, IsOnboarded: u.IsOnboarded}
}

// mainID is the row that holds the login of u's Space.
func mainID(u store.User) uuid.UUID {
	if u.OwnerUserID != nil {
		return *u.OwnerUserID
	}
	return u.ID
}

// Spaces lists every Space of the login userID belongs to, the main one first.
func (s *Service) Spaces(ctx context.Context, userID uuid.UUID) ([]Space, error) {
	q := store.New(s.pool)
	u, err := q.GetUserByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrUnauthenticated
	}
	if err != nil {
		return nil, fmt.Errorf("auth: spaces: %w", err)
	}
	rows, err := q.ListSpaces(ctx, mainID(u))
	if err != nil {
		return nil, fmt.Errorf("auth: spaces: %w", err)
	}
	out := make([]Space, len(rows))
	for i, r := range rows {
		out[i] = toSpace(r)
	}
	return out, nil
}

// CreateSpace adds an empty Space to the login; its setup starts when the user switches to it.
func (s *Service) CreateSpace(ctx context.Context, userID uuid.UUID, name string) (Space, error) {
	name = strings.TrimSpace(name)
	switch n := utf8.RuneCountInString(name); {
	case n == 0:
		return Space{}, &ValidationError{Fields: []FieldError{{"name", "REQUIRED"}}}
	case n > maxSpaceNameLen:
		return Space{}, &ValidationError{Fields: []FieldError{{"name", "TOO_LONG"}}}
	}
	var out Space
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := q.GetUserByID(ctx, userID)
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrUnauthenticated
		}
		if err != nil {
			return err
		}
		if u.IsDemo {
			return ErrDemoRestricted
		}
		// Serialises the limit check across concurrent creates.
		if err := q.LockUserForAccountLimit(ctx, mainID(u)); err != nil {
			return err
		}
		have, err := q.ListSpaces(ctx, mainID(u))
		if err != nil {
			return err
		}
		if len(have) >= LimitSpaces {
			return ErrSpaceLimit
		}
		row, err := q.CreateSpace(ctx, store.CreateSpaceParams{
			MainID: mainID(u), SpaceName: name, DisplayName: u.DisplayName, Locale: u.Locale, Timezone: u.Timezone,
		})
		out = toSpace(row)
		return err
	})
	if err != nil {
		return Space{}, fmt.Errorf("auth: create space: %w", err)
	}
	return out, nil
}

// SwitchSpace trades the refresh token of one Space for a session in another Space of the same
// login. Any other id is ErrSpaceNotFound and the token stays good.
func (s *Service) SwitchSpace(ctx context.Context, raw string, to uuid.UUID, c Client, ua string) (Session, error) {
	return s.rotate(ctx, raw, c, ua, &to)
}
