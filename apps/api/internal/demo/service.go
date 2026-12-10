// Package demo starts isolated demo workspaces (FR-AUTH-09).
package demo

import (
	"context"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Lifetime of a demo user before the purge job deletes it (FR-AUTH-09).
const Lifetime = 24 * time.Hour

const displayName = "Demo"

type Service struct {
	pool     *pgxpool.Pool
	sessions *auth.Service
	clock    func() time.Time
}

func NewService(pool *pgxpool.Pool, sessions *auth.Service, clock func() time.Time) *Service {
	return &Service{pool: pool, sessions: sessions, clock: clock}
}

// StartDemo creates a fresh, not onboarded demo user and its session; there is no sample data (D-44).
// shortcut: the Free Funds envelope (FR-ENV-01) is added here once the envelopes table exists.
func (s *Service) StartDemo(ctx context.Context, c auth.Client, ua string) (auth.Session, error) {
	expires := s.clock().Add(Lifetime)
	var sess auth.Session
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		u, err := q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: displayName, DemoExpiresAt: &expires})
		if err != nil {
			return err
		}
		sess, err = s.sessions.IssueSession(ctx, q, u, c, ua)
		return err
	})
	if err != nil {
		return auth.Session{}, fmt.Errorf("demo: start: %w", err)
	}
	return sess, nil
}

// PurgeExpired hard-deletes every demo user past its expiry together with the rows they own
// and returns how many users were removed (FR-SYS-04). It removes nothing while another run holds the lock.
func (s *Service) PurgeExpired(ctx context.Context) (int, error) {
	now := s.clock()
	var n int64
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		if locked, err := q.TryDemoPurgeLock(ctx); err != nil || !locked {
			return err
		}
		if err := q.AllowPurge(ctx); err != nil {
			return err
		}
		var err error
		n, err = q.DeleteExpiredDemoUsers(ctx, &now)
		return err
	})
	if err != nil {
		return 0, fmt.Errorf("demo: purge expired: %w", err)
	}
	return int(n), nil
}
