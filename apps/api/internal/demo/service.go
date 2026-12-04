// Package demo starts isolated demo workspaces (FR-AUTH-09).
package demo

import (
	"context"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Lifetime of a demo user before the purge job deletes it (FR-AUTH-09).
const Lifetime = 24 * time.Hour

const displayName = "Demo"

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock}
}

// StartDemo creates a fresh, not onboarded demo user; there is no sample data (D-44).
// shortcut: the Free Funds envelope (FR-ENV-01) is added here once the envelopes table exists.
func (s *Service) StartDemo(ctx context.Context) (auth.Profile, error) {
	expires := s.clock().Add(Lifetime)
	u, err := store.New(s.pool).CreateDemoUser(ctx, store.CreateDemoUserParams{
		DisplayName:   displayName,
		DemoExpiresAt: &expires,
	})
	if err != nil {
		return auth.Profile{}, fmt.Errorf("demo: create user: %w", err)
	}
	return auth.ProfileFromUser(u), nil
}
