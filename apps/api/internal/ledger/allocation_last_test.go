package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// FR-TRF-07: the lines of the newest allocation of the account that is still in force.
func TestLastAllocation(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	second := fundedAccount(t, svc, pool, user, 1_000_000)
	food, savings := newEnvelope(t, pool, user), newEnvelope(t, pool, user)

	get := func() ledger.LastAllocation {
		t.Helper()
		got, err := svc.LastAllocation(ctx, user, acc)
		if err != nil {
			t.Fatal(err)
		}
		return got
	}
	if got := get(); got.JournalID != uuid.Nil || len(got.Lines) != 0 || got.Lines == nil {
		t.Errorf("no allocation yet: %+v", got)
	}

	older := alloc(acc, line(food, 100_000))
	older.OccurredAt = now.Add(-time.Hour)
	first, err := svc.AllocateJournal(ctx, user, noKey, older)
	if err != nil {
		t.Fatal(err)
	}
	later := alloc(acc, line(food, 200_000), line(savings, 50_000))
	later.OccurredAt = now.Add(-time.Minute)
	newest, err := svc.AllocateJournal(ctx, user, noKey, later)
	if err != nil {
		t.Fatal(err)
	}
	// Another account's allocation, even a newer one, is not this account's.
	if _, err := svc.AllocateJournal(ctx, user, noKey, alloc(second, line(savings, 1))); err != nil {
		t.Fatal(err)
	}
	got := get()
	want := []ledger.AllocationLine{line(food, 200_000), line(savings, 50_000)}
	if got.JournalID != newest.ID || !got.OccurredAt.Equal(later.OccurredAt) || !reflect.DeepEqual(got.Lines, want) {
		t.Fatalf("newest: %+v, want %v", got, want)
	}

	// An amended allocation is represented by its newest version.
	amended, err := svc.Amend(ctx, user, noKey, newest.ID, ledger.AmendInput{AccountID: &acc, OccurredAt: later.OccurredAt, Lines: []ledger.AllocationLine{line(food, 10)}})
	if err != nil {
		t.Fatal(err)
	}
	if got := get(); got.JournalID != amended.Journal.ID || !reflect.DeepEqual(got.Lines, []ledger.AllocationLine{line(food, 10)}) {
		t.Errorf("after amend: %+v", got)
	}

	// A voided allocation is skipped: the one before it comes back, and with none left the list is empty.
	if _, err := svc.Reverse(ctx, user, noKey, amended.Journal.ID); err != nil {
		t.Fatal(err)
	}
	if got := get(); got.JournalID != first.ID || !reflect.DeepEqual(got.Lines, []ledger.AllocationLine{line(food, 100_000)}) {
		t.Errorf("after void: %+v", got)
	}
	// A Budget that has been archived since is left out (it would be refused).
	if _, err := svc.Reverse(ctx, user, noKey, first.ID); err != nil {
		t.Fatal(err)
	}
	if got := get(); len(got.Lines) != 0 || got.Lines == nil {
		t.Errorf("all voided: %+v", got)
	}
	again, err := svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 5), line(savings, 6)))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Reverse(ctx, user, noKey, again.ID); err != nil { // zero the cells so the Budget may be archived
		t.Fatal(err)
	}
	again, err = svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 5), line(savings, 6)))
	if err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, savings)
	if got := get(); got.JournalID != again.ID || !reflect.DeepEqual(got.Lines, []ledger.AllocationLine{line(food, 5)}) {
		t.Errorf("archived Budget: %+v", got)
	}

	if _, err := svc.LastAllocation(ctx, other, acc); !errors.Is(err, ledger.ErrNotFound) {
		t.Errorf("foreign account: %v", err)
	}
}
