// Package demo starts isolated demo workspaces (FR-AUTH-09).
package demo

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Lifetime of a demo user before the purge job deletes it (FR-AUTH-09).
const Lifetime = 24 * time.Hour

const displayName = "Demo"

// Profile is the user as handlers see it: no store types leak past this package.
type Profile struct {
	ID              uuid.UUID
	DisplayName     string
	Email           *string
	Role            string
	Locale          string
	BaseCurrency    string
	Timezone        string
	IncomeFrequency *string
	IncomeAnchor    *time.Time
	RatioNeeds      int
	RatioWants      int
	RatioSavings    int
	IsOnboarded     bool
	IsDemo          bool
	HasPassword     bool
	HasGoogle       bool
	DemoExpiresAt   *time.Time
}

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock}
}

// StartDemo creates a fresh, not onboarded demo user; there is no sample data (D-44).
// shortcut: the Free Funds envelope (FR-ENV-01) is added here once the envelopes table exists.
func (s *Service) StartDemo(ctx context.Context) (Profile, error) {
	expires := s.clock().Add(Lifetime)
	u, err := store.New(s.pool).CreateDemoUser(ctx, store.CreateDemoUserParams{
		DisplayName:   displayName,
		DemoExpiresAt: &expires,
	})
	if err != nil {
		return Profile{}, fmt.Errorf("demo: create user: %w", err)
	}
	return fromUser(u), nil
}

func fromUser(u store.User) Profile {
	var anchor *time.Time
	if u.IncomeAnchor.Valid {
		anchor = &u.IncomeAnchor.Time
	}
	return Profile{
		ID:              u.ID,
		DisplayName:     u.DisplayName,
		Email:           u.Email,
		Role:            u.Role,
		Locale:          u.Locale,
		BaseCurrency:    u.BaseCurrency,
		Timezone:        u.Timezone,
		IncomeFrequency: u.IncomeFrequency,
		IncomeAnchor:    anchor,
		RatioNeeds:      int(u.RatioNeeds),
		RatioWants:      int(u.RatioWants),
		RatioSavings:    int(u.RatioSavings),
		IsOnboarded:     u.IsOnboarded,
		IsDemo:          u.IsDemo,
		HasPassword:     u.PasswordHash != nil,
		HasGoogle:       u.GoogleSub != nil,
		DemoExpiresAt:   u.DemoExpiresAt,
	}
}
