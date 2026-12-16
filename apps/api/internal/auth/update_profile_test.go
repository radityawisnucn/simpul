package auth_test

import (
	"context"
	"errors"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

func sp(s string) *string { return &s }

func day(s string) *time.Time {
	d, err := time.Parse(time.DateOnly, s)
	if err != nil {
		panic(err)
	}
	return &d
}

func wantFields(t *testing.T, err error, want ...auth.FieldError) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || !reflect.DeepEqual(ve.Fields, want) {
		t.Fatalf("err = %v, want fields %v", err, want)
	}
}

func TestUpdateProfile_ChangesOnlySentFields(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	ctx := context.Background()

	p, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{Locale: sp("en")})
	if err != nil {
		t.Fatal(err)
	}
	if p.Locale != "en" || p.DisplayName != "Rani" || p.Timezone != "Asia/Jakarta" {
		t.Fatalf("profile = %+v", p)
	}
	got, err := f.svc.Me(ctx, s.User.ID)
	if err != nil || got.Locale != "en" {
		t.Fatalf("me = %+v, %v", got, err)
	}

	same, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{})
	if err != nil || !reflect.DeepEqual(same, got) {
		t.Fatalf("empty update: %+v, %v", same, err)
	}
}

func TestUpdateProfile_DisplayName(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	ctx := context.Background()

	p, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{DisplayName: sp("  Dewi Ayu  ")})
	if err != nil || p.DisplayName != "Dewi Ayu" {
		t.Fatalf("trim: %+v, %v", p, err)
	}
	_, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{DisplayName: sp("   ")})
	wantFields(t, err, auth.FieldError{Field: "displayName", Code: "REQUIRED"})
	_, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{DisplayName: sp(strings.Repeat("é", 61))})
	wantFields(t, err, auth.FieldError{Field: "displayName", Code: "TOO_LONG"})
	if p, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{DisplayName: sp(strings.Repeat("é", 60))}); err != nil || len([]rune(p.DisplayName)) != 60 {
		t.Fatalf("60 runes: %v", err)
	}
}

func TestUpdateProfile_LocaleAndTimezone(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	ctx := context.Background()

	_, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{Locale: sp("fr")})
	wantFields(t, err, auth.FieldError{Field: "locale", Code: "INVALID"})
	for _, tz := range []string{"Mars/Base", "", "Local"} {
		_, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{Timezone: sp(tz)})
		wantFields(t, err, auth.FieldError{Field: "timezone", Code: "INVALID"})
	}
	p, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{Timezone: sp("Asia/Makassar")})
	if err != nil || p.Timezone != "Asia/Makassar" {
		t.Fatalf("timezone: %+v, %v", p, err)
	}
	got, _ := f.svc.Me(ctx, s.User.ID)
	if got.Locale != "id" || got.Timezone != "Asia/Makassar" {
		t.Fatalf("a rejected request must change nothing: %+v", got)
	}
}

func TestUpdateProfile_IncomeSchedule(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	ctx := context.Background()
	need := auth.FieldError{Field: "incomeAnchor", Code: "REQUIRED"}

	for _, freq := range []string{"WEEKLY", "BIWEEKLY", "MONTHLY"} {
		_, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeFrequency: sp(freq)})
		wantFields(t, err, need)
	}
	_, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeFrequency: sp("YEARLY"), IncomeAnchor: day("2026-12-25")})
	wantFields(t, err, auth.FieldError{Field: "incomeFrequency", Code: "INVALID"})

	p, err := f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeFrequency: sp("MONTHLY"), IncomeAnchor: day("2026-12-25")})
	if err != nil || *p.IncomeFrequency != "MONTHLY" || !p.IncomeAnchor.Equal(*day("2026-12-25")) {
		t.Fatalf("monthly: %+v, %v", p, err)
	}
	// The stored anchor is enough when only the frequency changes.
	p, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeFrequency: sp("WEEKLY")})
	if err != nil || *p.IncomeFrequency != "WEEKLY" || p.IncomeAnchor == nil {
		t.Fatalf("weekly: %+v, %v", p, err)
	}
	p, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeAnchor: day("2027-01-01")})
	if err != nil || !p.IncomeAnchor.Equal(*day("2027-01-01")) || *p.IncomeFrequency != "WEEKLY" {
		t.Fatalf("anchor only: %+v, %v", p, err)
	}
	p, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeFrequency: sp("DAILY"), IncomeAnchor: day("2027-01-01")})
	if err != nil || *p.IncomeFrequency != "DAILY" || p.IncomeAnchor != nil {
		t.Fatalf("daily clears the anchor: %+v, %v", p, err)
	}
	// DAILY keeps no anchor: the rule drops it (spec 09 PATCH /me); the 00001_users.sql CHECK alone would allow one.
	p, err = f.svc.UpdateProfile(ctx, s.User.ID, auth.ProfileUpdate{IncomeAnchor: day("2027-01-01")})
	if err != nil || p.IncomeAnchor != nil {
		t.Fatalf("anchor on DAILY: %+v, %v", p, err)
	}
}

func TestUpdateProfile_UnknownUser(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	if err := f.svc.DeleteAccount(context.Background(), s.User.ID, auth.DeleteInput{Password: sp(goodPassword)}); err != nil {
		t.Fatal(err)
	}
	_, err := f.svc.UpdateProfile(context.Background(), s.User.ID, auth.ProfileUpdate{Locale: sp("en")})
	if !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}
