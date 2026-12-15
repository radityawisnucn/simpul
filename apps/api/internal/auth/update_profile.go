package auth

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// ProfileUpdate holds the fields a PATCH /me sent; nil means "leave as is".
type ProfileUpdate struct {
	DisplayName     *string
	Locale          *string
	Timezone        *string
	IncomeFrequency *string
	IncomeAnchor    *time.Time
}

func validTimezone(name string) bool {
	if name == "" || name == "Local" {
		return false
	}
	_, err := time.LoadLocation(name)
	return err == nil
}

func (s *Service) UpdateProfile(ctx context.Context, userID uuid.UUID, in ProfileUpdate) (Profile, error) {
	var ve ValidationError
	var name string
	if in.DisplayName != nil {
		name = strings.TrimSpace(*in.DisplayName)
		switch n := utf8.RuneCountInString(name); {
		case n == 0:
			ve.Fields = append(ve.Fields, FieldError{"displayName", "REQUIRED"})
		case n > maxDisplayNameLen:
			ve.Fields = append(ve.Fields, FieldError{"displayName", "TOO_LONG"})
		}
	}
	if in.Locale != nil && *in.Locale != "id" && *in.Locale != "en" {
		ve.Fields = append(ve.Fields, FieldError{"locale", "INVALID"})
	}
	if in.Timezone != nil && !validTimezone(*in.Timezone) {
		ve.Fields = append(ve.Fields, FieldError{"timezone", "INVALID"})
	}
	if f := in.IncomeFrequency; f != nil {
		switch *f {
		case "DAILY", "WEEKLY", "BIWEEKLY", "MONTHLY":
		default:
			ve.Fields = append(ve.Fields, FieldError{"incomeFrequency", "INVALID"})
		}
	}
	if len(ve.Fields) > 0 {
		return Profile{}, &ve
	}

	var out Profile
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// NO KEY UPDATE, not FOR UPDATE: it still serialises this read-merge-write and stays compatible with ledger lock order.
		if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
			return err
		}
		u, err := q.GetUserByID(ctx, userID)
		if err != nil {
			return err
		}
		p := store.UpdateUserProfileParams{
			ID: u.ID, DisplayName: u.DisplayName, Locale: u.Locale, Timezone: u.Timezone,
			IncomeFrequency: u.IncomeFrequency, IncomeAnchor: u.IncomeAnchor,
		}
		if in.DisplayName != nil {
			p.DisplayName = name
		}
		if in.Locale != nil {
			p.Locale = *in.Locale
		}
		if in.Timezone != nil {
			p.Timezone = *in.Timezone
		}
		if in.IncomeFrequency != nil {
			p.IncomeFrequency = in.IncomeFrequency
		}
		if in.IncomeAnchor != nil {
			p.IncomeAnchor = pgtype.Date{Time: *in.IncomeAnchor, Valid: true}
		}
		switch {
		case p.IncomeFrequency != nil && *p.IncomeFrequency == "DAILY":
			p.IncomeAnchor = pgtype.Date{}
		case p.IncomeFrequency != nil && !p.IncomeAnchor.Valid:
			return &ValidationError{Fields: []FieldError{{"incomeAnchor", "REQUIRED"}}}
		}
		u, err = q.UpdateUserProfile(ctx, p)
		if err != nil {
			return err
		}
		out = ProfileFromUser(u)
		return nil
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return Profile{}, ErrUnauthenticated
	}
	if err != nil {
		var ve *ValidationError
		if errors.As(err, &ve) {
			return Profile{}, err
		}
		return Profile{}, fmt.Errorf("auth: update profile: %w", err)
	}
	return out, nil
}
