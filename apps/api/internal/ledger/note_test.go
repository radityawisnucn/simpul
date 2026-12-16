package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func incomeAt(t *testing.T, svc *ledger.Service, user, acc uuid.UUID, amount int64, at time.Time) uuid.UUID {
	t.Helper()
	in := entry(acc, amount)
	in.OccurredAt = at
	res, err := svc.Income(context.Background(), user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	return res.Journal.ID
}

// FR-TXN-05: the note changes in place; nothing else about the journal moves.
func TestSetNote(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	id := incomeAt(t, svc, user, acc, 500, now)
	before, err := svc.Get(ctx, user, id)
	if err != nil {
		t.Fatal(err)
	}

	for _, tt := range []struct {
		name     string
		in, want *string
	}{
		{"set and trimmed", ptr(" kopi "), ptr("kopi")},
		{"140 characters", ptr(strings.Repeat("é", 140)), ptr(strings.Repeat("é", 140))},
		{"empty clears", ptr("  "), nil},
		{"set again", ptr("susu"), ptr("susu")},
		{"null clears", nil, nil},
	} {
		got, err := svc.SetNote(ctx, user, id, tt.in)
		if err != nil {
			t.Fatalf("%s: %v", tt.name, err)
		}
		want := before
		want.Note = tt.want
		if !reflect.DeepEqual(got, want) {
			t.Errorf("%s: %+v, want %+v", tt.name, got, want)
		}
		if read, err := svc.Get(ctx, user, id); err != nil || !reflect.DeepEqual(read, want) {
			t.Errorf("%s: stored %+v %v", tt.name, read, err)
		}
	}

	// A voided journal keeps an editable note.
	if _, err := svc.Reverse(ctx, user, noKey, id); err != nil {
		t.Fatal(err)
	}
	if got, err := svc.SetNote(ctx, user, id, ptr("batal")); err != nil || got.Note == nil || *got.Note != "batal" || got.ReversedAt == nil {
		t.Errorf("voided: %+v %v", got, err)
	}
	wantClean(t, pool)
}

func TestSetNote_Refused(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	id := incomeAt(t, svc, user, newAccount(t, pool, user, true), 500, now)
	if _, err := svc.SetNote(ctx, user, id, ptr("asli")); err != nil {
		t.Fatal(err)
	}

	var ve *auth.ValidationError
	_, err := svc.SetNote(ctx, user, id, ptr(strings.Repeat("a", 141)))
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "note", Code: "TOO_LONG"}) {
		t.Errorf("too long: %v", err)
	}
	// Postgres rejects a NUL byte in text, so it must be refused as a validation error, not a 500.
	_, err = svc.SetNote(ctx, user, id, ptr("a\x00b"))
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "note", Code: "INVALID"}) {
		t.Errorf("NUL: %v", err)
	}
	for name, c := range map[string]struct{ user, id uuid.UUID }{"foreign": {other, id}, "unknown": {user, uuid.New()}} {
		if _, err := svc.SetNote(ctx, c.user, c.id, ptr("x")); !errors.Is(err, ledger.ErrJournalNotFound) {
			t.Errorf("%s: err = %v, want ErrJournalNotFound", name, err)
		}
	}
	if got, err := svc.Get(ctx, user, id); err != nil || got.Note == nil || *got.Note != "asli" {
		t.Errorf("note = %+v %v", got.Note, err)
	}
}
