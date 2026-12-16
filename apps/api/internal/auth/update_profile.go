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

// Check returns the field errors of the fields that are set. POST /onboarding/complete shares it.
func (in ProfileUpdate) Check() []FieldError {
	var fields []FieldError
	if in.DisplayName != nil {
		switch n := utf8.RuneCountInString(strings.TrimSpace(*in.DisplayName)); {
		case n == 0:
			fields = append(fields, FieldError{"displayName", "REQUIRED"})
		case n > maxDisplayNameLen:
			fields = append(fields, FieldError{"displayName", "TOO_LONG"})
		}
	}
	if in.Locale != nil && *in.Locale != "id" && *in.Locale != "en" {
		fields = append(fields, FieldError{"locale", "INVALID"})
	}
	if in.Timezone != nil && !validTimezone(*in.Timezone) {
		fields = append(fields, FieldError{"timezone", "INVALID"})
	}
	if f := in.IncomeFrequency; f != nil {
		switch *f {
		case "DAILY", "WEEKLY", "BIWEEKLY", "MONTHLY":
		default:
			fields = append(fields, FieldError{"incomeFrequency", "INVALID"})
		}
	}
	return fields
}

// IncomeAnchor applies the schedule rule: DAILY has no anchor, any other frequency needs one.
func IncomeAnchor(frequency *string, anchor pgtype.Date) (pgtype.Date, error) {
	switch {
	case frequency != nil && *frequency == "DAILY":
		return pgtype.Date{}, nil
	case frequency != nil && !anchor.Valid:
		return anchor, &ValidationError{Fields: []FieldError{{"incomeAnchor", "REQUIRED"}}}
	}
	return anchor, nil
}

func (s *Service) UpdateProfile(ctx context.Context, userID uuid.UUID, in ProfileUpdate) (Profile, error) {
	if fields := in.Check(); len(fields) > 0 {
		return Profile{}, &ValidationError{Fields: fields}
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
			p.DisplayName = strings.TrimSpace(*in.DisplayName)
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
		if p.IncomeAnchor, err = IncomeAnchor(p.IncomeFrequency, p.IncomeAnchor); err != nil {
			return err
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
