package auth

import (
	"context"
	"fmt"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Retention of spec 8.6.
const (
	otpRetention          = 24 * time.Hour       // after expiry
	refreshTokenRetention = 7 * 24 * time.Hour   // after expiry or revocation
	auditRetention        = 180 * 24 * time.Hour // after the event
)

// PurgeResetOTPs deletes password reset codes 24 hours after they expired (hourly job).
func (s *Service) PurgeResetOTPs(ctx context.Context) (int64, error) {
	n, err := store.New(s.pool).DeleteExpiredOTPs(ctx, s.now().Add(-otpRetention))
	if err != nil {
		return 0, fmt.Errorf("auth: purge reset otps: %w", err)
	}
	return n, nil
}

// PurgeRefreshTokens deletes refresh tokens 7 days after they expired or were revoked (daily job).
func (s *Service) PurgeRefreshTokens(ctx context.Context) (int64, error) {
	n, err := store.New(s.pool).DeleteStaleRefreshTokens(ctx, s.now().Add(-refreshTokenRetention))
	if err != nil {
		return 0, fmt.Errorf("auth: purge refresh tokens: %w", err)
	}
	return n, nil
}

// PurgeAudit deletes audit rows older than 180 days (daily job).
func (s *Service) PurgeAudit(ctx context.Context) (int64, error) {
	n, err := store.New(s.pool).DeleteOldAudit(ctx, s.now().Add(-auditRetention))
	if err != nil {
		return 0, fmt.Errorf("auth: purge audit: %w", err)
	}
	return n, nil
}
