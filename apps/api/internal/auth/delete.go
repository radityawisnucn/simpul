package auth

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// googleReauthMaxAge is how old a Google ID token may be to confirm an account deletion.
const googleReauthMaxAge = 5 * time.Minute

// googleClockSkew tolerates an issuer clock slightly ahead of ours.
const googleClockSkew = time.Minute

type DeleteInput struct{ Password, GoogleIDToken *string }

// DeleteAccount hard-deletes the user and every row they own. Users with a password confirm with
// it; Google-only users confirm with a fresh ID token of their own Google account.
func (s *Service) DeleteAccount(ctx context.Context, userID uuid.UUID, in DeleteInput) error {
	u, err := store.New(s.pool).GetUserByID(ctx, userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return ErrUnauthenticated
	}
	if errors.Is(err, ErrUnauthenticated) {
		return err
	}
	if err != nil {
		return fmt.Errorf("auth: delete account: %w", err)
	}
	if u.IsDemo {
		return ErrDemoRestricted
	}
	if u.OwnerUserID != nil {
		return ErrSpaceRestricted
	}
	if err := s.confirmDelete(ctx, u, in); err != nil {
		return err
	}
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// Same order as every other money path: user row (NO KEY UPDATE, so a posting's foreign key
		// check still passes), then every account in id order, then the delete. A plain FOR UPDATE
		// on the user would deadlock with a posting that already holds an account lock.
		// The user's Spaces go with it, so each is locked the same way.
		spaces, err := q.ListSpaces(ctx, u.ID)
		if err != nil {
			return err
		}
		for _, sp := range spaces {
			if err := q.LockUserForAccountLimit(ctx, sp.ID); err != nil {
				return err
			}
			if _, err := q.LockUserAccounts(ctx, sp.ID); err != nil {
				return err
			}
		}
		if err := q.AllowPurge(ctx); err != nil {
			return err
		}
		n, err := q.DeleteUser(ctx, u.ID)
		if err != nil {
			return err
		}
		if n == 0 { // a concurrent delete won the race
			return ErrUnauthenticated
		}
		return writeAudit(ctx, q, nil, auditAccountDeleted, auditEntityUser, &u.ID)
	})
	if err != nil {
		return fmt.Errorf("auth: delete account: %w", err)
	}
	return nil
}

func (s *Service) confirmDelete(ctx context.Context, u store.User, in DeleteInput) error {
	if u.PasswordHash != nil {
		if in.Password == nil || *in.Password == "" {
			return &ValidationError{Fields: []FieldError{{"password", "REQUIRED"}}}
		}
		if ok, err := VerifyPassword(*u.PasswordHash, *in.Password); err != nil || !ok {
			return ErrInvalidCredentials
		}
		return nil
	}
	if in.GoogleIDToken == nil || *in.GoogleIDToken == "" {
		return &ValidationError{Fields: []FieldError{{"googleIdToken", "REQUIRED"}}}
	}
	if s.google == nil || u.GoogleSub == nil {
		return ErrInvalidCredentials
	}
	id, err := s.google.Verify(ctx, *in.GoogleIDToken)
	if err != nil || id.Sub != *u.GoogleSub {
		return ErrInvalidCredentials
	}
	now := s.now()
	if id.IssuedAt.Before(now.Add(-googleReauthMaxAge)) || id.IssuedAt.After(now.Add(googleClockSkew)) {
		return ErrInvalidCredentials
	}
	return nil
}
