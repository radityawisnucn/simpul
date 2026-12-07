package auth

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"errors"
	"fmt"
	"math/big"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	otpTTL         = 10 * time.Minute
	otpMaxAttempts = 5
	otpMaxPerHour  = 3
)

func otpHash(userID uuid.UUID, code string) string {
	sum := sha256.Sum256([]byte(userID.String() + ":" + code))
	return hex.EncodeToString(sum[:])
}

func newOTPCode() (string, error) {
	n, err := rand.Int(rand.Reader, big.NewInt(1_000_000))
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%06d", n.Int64()), nil
}

// RequestPasswordReset mails a reset code. Unknown, demo and rate-limited addresses and mail
// failures all return nil so the caller cannot tell them apart.
func (s *Service) RequestPasswordReset(ctx context.Context, email string) error {
	email = normalizeEmail(email)
	if !validEmail(email) {
		return &ValidationError{Fields: []FieldError{{"email", "INVALID"}}}
	}
	var msg *mail.Message
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := q.GetUserByEmail(ctx, &email)
		if errors.Is(err, pgx.ErrNoRows) {
			return nil
		}
		if err != nil {
			return err
		}
		if u.IsDemo {
			return nil
		}
		if err := q.LockUserForUpdate(ctx, u.ID); err != nil {
			return err
		}
		now := s.now()
		n, err := q.CountOTPsSince(ctx, store.CountOTPsSinceParams{UserID: u.ID, CreatedAt: now.Add(-time.Hour)})
		if err != nil {
			return err
		}
		if n >= otpMaxPerHour {
			return nil
		}
		code, err := newOTPCode()
		if err != nil {
			return err
		}
		if _, err := q.CreateOTP(ctx, store.CreateOTPParams{UserID: u.ID, CodeHash: otpHash(u.ID, code), ExpiresAt: now.Add(otpTTL), CreatedAt: now}); err != nil {
			return err
		}
		m := resetMail(u.Locale, email, code)
		msg = &m
		return nil
	})
	if err != nil {
		return fmt.Errorf("auth: request password reset: %w", err)
	}
	if msg == nil || s.mailer == nil {
		return nil
	}
	// Detached so a client that disconnects does not cancel the mail; the mailer has its own timeout.
	if err := s.mailer.Send(context.WithoutCancel(ctx), *msg); err != nil && s.log != nil {
		// No address or code in the log (NFR-OBS-01); the mailer errors carry neither.
		s.log.ErrorContext(ctx, "password reset mail failed", "err", err, "request_id", platform.RequestIDFrom(ctx))
	}
	return nil
}

// ResetPassword sets a new password with the newest reset code and revokes every refresh token.
func (s *Service) ResetPassword(ctx context.Context, email, code, newPassword string) error {
	if p := PasswordProblem(newPassword); p != "" {
		return &ValidationError{Fields: []FieldError{{"newPassword", p}}}
	}
	hash, err := HashPassword(newPassword)
	if err != nil {
		return fmt.Errorf("auth: hash password: %w", err)
	}
	email = normalizeEmail(email)
	var wrong bool
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := q.GetUserByEmail(ctx, &email)
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrOTPInvalid
		}
		if err != nil {
			return err
		}
		otp, err := q.GetLatestOTPForUpdate(ctx, u.ID)
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrOTPInvalid
		}
		if err != nil {
			return err
		}
		now := s.now()
		if otp.UsedAt != nil || !now.Before(otp.ExpiresAt) || otp.Attempts >= otpMaxAttempts {
			return ErrOTPInvalid
		}
		if subtle.ConstantTimeCompare([]byte(otp.CodeHash), []byte(otpHash(u.ID, code))) != 1 {
			// Commit the attempt, then report the wrong code.
			wrong = true
			return q.IncrementOTPAttempts(ctx, store.IncrementOTPAttemptsParams{ID: otp.ID, UserID: u.ID})
		}
		if err := q.UpdatePasswordHash(ctx, store.UpdatePasswordHashParams{ID: u.ID, PasswordHash: &hash}); err != nil {
			return err
		}
		if err := q.MarkOTPUsed(ctx, store.MarkOTPUsedParams{ID: otp.ID, UserID: u.ID, UsedAt: &now}); err != nil {
			return err
		}
		if err := q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: u.ID, RevokedAt: &now}); err != nil {
			return err
		}
		return writeAudit(ctx, q, &u.ID, auditPasswordReset, auditEntityUser, &u.ID)
	})
	if errors.Is(err, ErrOTPInvalid) {
		return ErrOTPInvalid
	}
	if err != nil {
		return fmt.Errorf("auth: reset password: %w", err)
	}
	if wrong {
		return ErrOTPInvalid
	}
	return nil
}
