package auth

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

var errDemoToken = &ValidationError{Fields: []FieldError{{"demoToken", "INVALID"}}}

// keepDemo gives what was made without an account to the login `to`, in the caller's transaction, and returns
// the user its session is for (BR-42, ADR-0072). token is the access token of the demo: whoever holds it could
// read all of it already. No token keeps nothing.
//
// Journals and balances never move: the user rows change hands. An account with nothing in it hands its login to
// the demo's own row; any other gets the demo's row as one more Space.
func (s *Service) keepDemo(ctx context.Context, q *store.Queries, to store.User, token string, now time.Time) (store.User, error) {
	if token == "" {
		return to, nil
	}
	id, err := s.tokens.ParseAccess(token)
	if err != nil {
		return store.User{}, errDemoToken
	}
	demo, err := liveDemo(ctx, q, id, now)
	if err != nil {
		return store.User{}, err
	}
	first, second := demo.ID, to.ID
	if bytes.Compare(first[:], second[:]) > 0 {
		first, second = second, first
	}
	for _, id := range []uuid.UUID{first, second} {
		if err := q.LockUserForUpdate(ctx, id); err != nil {
			return store.User{}, fmt.Errorf("lock user: %w", err)
		}
	}
	// Read again under the locks: another sign-in may have taken this demo, or the purge removed it.
	if demo, err = liveDemo(ctx, q, demo.ID, now); err != nil {
		return store.User{}, err
	}
	if to, err = q.GetUserByID(ctx, to.ID); err != nil {
		return store.User{}, fmt.Errorf("get user: %w", err)
	}
	mine, err := q.ListSpaces(ctx, to.ID)
	if err != nil {
		return store.User{}, fmt.Errorf("list spaces: %w", err)
	}
	theirs, err := q.ListSpaces(ctx, demo.ID)
	if err != nil {
		return store.User{}, fmt.Errorf("list demo spaces: %w", err)
	}
	if err := q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: demo.ID, RevokedAt: &now}); err != nil {
		return store.User{}, fmt.Errorf("end demo sessions: %w", err)
	}

	if !to.IsOnboarded && len(mine) == 1 {
		// Gone first: the email and the Google id are unique.
		if err := removeUser(ctx, q, to.ID); err != nil {
			return store.User{}, err
		}
		if err := q.KeepDemoSpaces(ctx, store.KeepDemoSpacesParams{FromID: demo.ID, ToID: demo.ID, DisplayName: to.DisplayName}); err != nil {
			return store.User{}, fmt.Errorf("keep spaces: %w", err)
		}
		u, err := q.GiveDemoLogin(ctx, store.GiveDemoLoginParams{
			ID: demo.ID, Email: to.Email, PasswordHash: to.PasswordHash, GoogleSub: to.GoogleSub, DisplayName: to.DisplayName,
		})
		if err != nil {
			return store.User{}, fmt.Errorf("give login: %w", err)
		}
		return u, nil
	}

	own, sampled := 0, false
	for _, sp := range mine {
		if sp.IsSample {
			sampled = true
		} else {
			own++
		}
	}
	for _, sp := range theirs {
		switch {
		case sp.IsSample && sampled:
			if err := removeUser(ctx, q, sp.ID); err != nil {
				return store.User{}, err
			}
		case !sp.IsSample && (sp.ID != demo.ID || demo.IsOnboarded):
			own++
		}
	}
	if own > LimitSpaces {
		return store.User{}, ErrSpaceLimit
	}
	if err := q.KeepDemoSpaces(ctx, store.KeepDemoSpacesParams{FromID: demo.ID, ToID: to.ID, DisplayName: to.DisplayName}); err != nil {
		return store.User{}, fmt.Errorf("keep spaces: %w", err)
	}
	if !demo.IsOnboarded {
		return to, removeUser(ctx, q, demo.ID)
	}
	name := "Dari HP ini"
	if demo.Locale == "en" {
		name = "From this phone"
	}
	u, err := q.TurnDemoIntoSpace(ctx, store.TurnDemoIntoSpaceParams{ID: demo.ID, ToID: to.ID, SpaceName: name, DisplayName: to.DisplayName})
	if err != nil {
		return store.User{}, fmt.Errorf("turn demo into space: %w", err)
	}
	return u, nil
}

// liveDemo is the main row of the demo that id belongs to.
func liveDemo(ctx context.Context, q *store.Queries, id uuid.UUID, now time.Time) (store.User, error) {
	u, err := q.GetUserByID(ctx, id)
	if err == nil && u.OwnerUserID != nil {
		u, err = q.GetUserByID(ctx, *u.OwnerUserID)
	}
	if errors.Is(err, pgx.ErrNoRows) {
		return store.User{}, errDemoToken
	}
	if err != nil {
		return store.User{}, fmt.Errorf("get demo: %w", err)
	}
	if !u.IsDemo || u.DemoExpiresAt == nil || !u.DemoExpiresAt.After(now) {
		return store.User{}, errDemoToken
	}
	return u, nil
}

// removeUser deletes a user row with everything in it, in the order of DeleteAccount.
func removeUser(ctx context.Context, q *store.Queries, id uuid.UUID) error {
	if _, err := q.LockUserAccounts(ctx, id); err != nil {
		return fmt.Errorf("lock accounts: %w", err)
	}
	if err := q.AllowPurge(ctx); err != nil {
		return fmt.Errorf("allow purge: %w", err)
	}
	if _, err := q.DeleteUser(ctx, id); err != nil {
		return fmt.Errorf("delete user: %w", err)
	}
	return nil
}
