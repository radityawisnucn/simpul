package auth

import (
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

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
	// SpaceName is nil in the main Space (ADR-0030).
	SpaceName *string
}

// ProfileFromUser maps a stored user to its handler-facing profile.
func ProfileFromUser(u store.User) Profile {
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
		SpaceName:       u.SpaceName,
	}
}
