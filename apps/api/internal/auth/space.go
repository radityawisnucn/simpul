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
	// LimitSpaces counts the main Space too, and leaves out the sample one.
	LimitSpaces     = 5
	maxSpaceNameLen = 40
)

// Space is one set of money under a login (ADR-0030). ID is the user id its rows carry.
type Space struct {
	ID          uuid.UUID
	Name        *string // nil for the main Space
	IsOnboarded bool
	IsSample    bool
}

func toSpace(u store.User) Space {
	return Space{ID: u.ID, Name: u.SpaceName, IsOnboarded: u.IsOnboarded, IsSample: u.IsSample}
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
		// Serialises the limit check across concurrent creates.
		if err := q.LockUserForAccountLimit(ctx, mainID(u)); err != nil {
			return err
		}
		have, err := q.ListSpaces(ctx, mainID(u))
		if err != nil {
			return err
		}
		own := 0
		for _, sp := range have {
			if !sp.IsSample {
				own++
			}
		}
		if own >= LimitSpaces {
			return ErrSpaceLimit
		}
		out, err = insertSpace(ctx, q, u, name, false)
		return err
	})
	if err != nil {
		return Space{}, fmt.Errorf("auth: create space: %w", err)
	}
	return out, nil
}

// insertSpace adds a Space to the login of u. The Space of a demo is a demo, with the same limits and expiry.
func insertSpace(ctx context.Context, q *store.Queries, u store.User, name string, sample bool) (Space, error) {
	row, err := q.CreateSpace(ctx, store.CreateSpaceParams{
		MainID: mainID(u), SpaceName: name, DisplayName: u.DisplayName, Locale: u.Locale, Timezone: u.Timezone,
		IsDemo: u.IsDemo, DemoExpiresAt: u.DemoExpiresAt, IsSample: sample,
	})
	return toSpace(row), err
}

// CreateSampleSpaceTx adds the Space for sample data to the login of userID, still empty. When there is one
// already it returns that one and made is false.
func CreateSampleSpaceTx(ctx context.Context, q *store.Queries, userID uuid.UUID) (sp Space, made bool, err error) {
	u, err := q.GetUserByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return Space{}, false, ErrUnauthenticated
	}
	if err != nil {
		return Space{}, false, fmt.Errorf("get user: %w", err)
	}
	if err := q.LockUserForAccountLimit(ctx, mainID(u)); err != nil {
		return Space{}, false, fmt.Errorf("lock user: %w", err)
	}
	have, err := q.ListSpaces(ctx, mainID(u))
	if err != nil {
		return Space{}, false, fmt.Errorf("list spaces: %w", err)
	}
	for _, sp := range have {
		if sp.IsSample {
			return toSpace(sp), false, nil
		}
	}
	name := "Contoh"
	if u.Locale == "en" {
		name = "Sample"
	}
	sp, err = insertSpace(ctx, q, u, name, true)
	return sp, err == nil, err
}

// DeleteSpace removes the Space id of the login userID belongs to, with everything in it. The main Space, which is
// the account itself (DeleteAccount), and the one the caller is in are ErrSpaceRestricted.
func (s *Service) DeleteSpace(ctx context.Context, userID, id uuid.UUID) error {
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := q.GetUserByID(ctx, userID)
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrUnauthenticated
		}
		if err != nil {
			return err
		}
		sp, err := q.GetSpace(ctx, store.GetSpaceParams{ID: id, MainID: mainID(u)})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrSpaceNotFound
		}
		if err != nil {
			return err
		}
		if sp.ID == mainID(u) || sp.ID == userID {
			return ErrSpaceRestricted
		}
		// The order of DeleteAccount: the user row, then its accounts, then the delete.
		if err := q.LockUserForAccountLimit(ctx, id); err != nil {
			return err
		}
		if _, err := q.LockUserAccounts(ctx, id); err != nil {
			return err
		}
		if err := q.AllowPurge(ctx); err != nil {
			return err
		}
		n, err := q.DeleteUser(ctx, id)
		if err == nil && n == 0 { // a concurrent delete won the race
			return ErrSpaceNotFound
		}
		return err
	})
	if err != nil {
		return fmt.Errorf("auth: delete space: %w", err)
	}
	return nil
}

// SwitchSpace trades the refresh token of one Space for a session in another Space of the same
// login. Any other id is ErrSpaceNotFound and the token stays good.
func (s *Service) SwitchSpace(ctx context.Context, raw string, to uuid.UUID, c Client, ua string) (Session, error) {
	return s.rotate(ctx, raw, c, ua, &to)
}
