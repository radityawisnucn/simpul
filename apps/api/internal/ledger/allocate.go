package ledger

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type AllocationLine struct {
	EnvelopeID  uuid.UUID
	AmountMinor int64
}

// MaxAllocationLines is the number of Budgets one allocation may fill (FR-TRF-06); a user has at most 30.
const MaxAllocationLines = 30

// AllocateInput is POST /allocations. A zero OccurredAt means now.
type AllocateInput struct {
	AccountID  uuid.UUID
	OccurredAt time.Time
	Lines      []AllocationLine
}

// AllocateJournal allocates Free Funds of one account to Budgets in one ALLOCATION journal (FR-TRF-06).
// Total above the Free Funds cell is ErrInsufficientFunds and writes nothing.
func (s *Service) AllocateJournal(ctx context.Context, userID uuid.UUID, key idempotency.Key, in AllocateInput) (JournalDetail, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (JournalDetail, error) {
		// Validated inside Run, so a stored key answers first: a replay must not fail on a moved clock.
		fields := allocationFields(in.Lines)
		at := in.OccurredAt
		if at.IsZero() {
			at = s.clock()
		} else if s.outsideWindow(at) {
			fields = append(fields, auth.FieldError{Field: "occurredAt", Code: "INVALID"})
		}
		if len(fields) > 0 {
			return JournalDetail{}, &auth.ValidationError{Fields: fields}
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return JournalDetail{}, err
		}
		acct, err := lockLeaf(ctx, q, userID, in.AccountID)
		if err != nil {
			return JournalDetail{}, err
		}
		if err := freeFundsFields(ctx, q, userID, in.Lines); err != nil {
			return JournalDetail{}, err
		}
		j, err := Allocate(ctx, q, userID, demo, acct, in.Lines, at)
		if err != nil {
			return JournalDetail{}, err
		}
		_, postings, err := readJournal(ctx, q, userID, j.ID)
		if err != nil {
			return JournalDetail{}, err
		}
		return newDetail(j, postings), nil
	})
	if err != nil {
		return JournalDetail{}, fmt.Errorf("ledger: allocate: %w", err)
	}
	return res, nil
}

// allocationFields checks the lines without the database: their number, each amount, a Budget on every
// line and no Budget twice. Paths are those of the request body.
func allocationFields(lines []AllocationLine) []auth.FieldError {
	if len(lines) < 1 || len(lines) > MaxAllocationLines {
		return []auth.FieldError{{Field: "lines", Code: "INVALID"}}
	}
	var fields []auth.FieldError
	seen := make(map[uuid.UUID]bool, len(lines))
	for i, l := range lines {
		if l.AmountMinor < 1 || l.AmountMinor > MaxAmountMinor {
			fields = append(fields, auth.FieldError{Field: fmt.Sprintf("lines[%d].amountMinor", i), Code: "INVALID"})
		}
		switch {
		case l.EnvelopeID == uuid.Nil:
			fields = append(fields, auth.FieldError{Field: fmt.Sprintf("lines[%d].envelopeId", i), Code: "REQUIRED"})
		case seen[l.EnvelopeID]:
			fields = append(fields, auth.FieldError{Field: fmt.Sprintf("lines[%d].envelopeId", i), Code: "DUPLICATE"})
		}
		seen[l.EnvelopeID] = true
	}
	return fields
}

// freeFundsFields refuses Free Funds as a line, which needs the id of the user's Free Funds.
func freeFundsFields(ctx context.Context, q *store.Queries, userID uuid.UUID, lines []AllocationLine) error {
	ff, err := q.GetFreeFundsID(ctx, userID)
	if err != nil {
		return fmt.Errorf("get free funds: %w", err)
	}
	var fields []auth.FieldError
	for i, l := range lines {
		if l.EnvelopeID == ff {
			fields = append(fields, auth.FieldError{Field: fmt.Sprintf("lines[%d].envelopeId", i), Code: "NOT_ALLOWED"})
		}
	}
	if len(fields) > 0 {
		return &auth.ValidationError{Fields: fields}
	}
	return nil
}

// checkAllocation validates lines against the database and returns the Free Funds id and the total. It
// holds everything an ALLOCATION must satisfy before a posting is written (BR-04, INV-5, INV-9).
func checkAllocation(ctx context.Context, q *store.Queries, userID uuid.UUID, a store.Account, lines []AllocationLine) (ff uuid.UUID, total int64, err error) {
	if a.IsArchived {
		return ff, 0, ErrArchived
	}
	ff, err = q.GetFreeFundsID(ctx, userID)
	if err != nil {
		return ff, 0, fmt.Errorf("get free funds: %w", err)
	}
	seen := make(map[uuid.UUID]bool, len(lines))
	for _, l := range lines {
		if l.AmountMinor < 1 || l.AmountMinor > MaxAmountMinor || l.EnvelopeID == ff || seen[l.EnvelopeID] {
			return ff, 0, ErrInvalidAllocation
		}
		seen[l.EnvelopeID] = true
	}
	has, err := q.AccountHasActivePockets(ctx, store.AccountHasActivePocketsParams{UserID: userID, ParentAccountID: &a.ID})
	if err != nil {
		return ff, 0, fmt.Errorf("check pockets: %w", err)
	}
	if has {
		return ff, 0, ErrAccountHasPockets
	}
	for i := range lines {
		if _, err := envelopeFor(ctx, q, userID, a, &lines[i].EnvelopeID); err != nil {
			return ff, 0, err
		}
		// Cannot overflow: every line passed envelopeFor, so the lines are distinct live Budgets (at most 30 per user).
		total += lines[i].AmountMinor
	}
	return ff, total, nil
}

// allocationDraftLines is the posting list of an ALLOCATION (BR-04) for an amendment: Free Funds first.
func allocationDraftLines(ctx context.Context, q *store.Queries, userID uuid.UUID, a store.Account, lines []AllocationLine) ([]line, error) {
	if err := freeFundsFields(ctx, q, userID, lines); err != nil {
		return nil, err
	}
	ff, total, err := checkAllocation(ctx, q, userID, a, lines)
	if err != nil {
		return nil, err
	}
	out := make([]line, 0, len(lines)+1)
	out = append(out, line{a, &ff, -total})
	for i := range lines {
		out = append(out, line{a, &lines[i].EnvelopeID, lines[i].AmountMinor})
	}
	return out, nil
}

// Allocate moves money from Free Funds into envelopes on one account in a single ALLOCATION journal
// (BR-04): one negative Free Funds posting for the total and one positive posting per line. The
// account balance does not change. The caller's transaction holds the account's lock (or owns the
// row) and holds the user lock when demo is true (insertJournal's demo count relies on it), as for
// OpenBalance; this helper opens no transaction. The caller must roll back on any error:
// ErrInsufficientFunds is found after the journal and the Free Funds posting are written.
// Free Funds may not go below zero here, although BR-03 lets a cell go negative in general.
// With no lines it writes nothing and returns the zero journal.
func Allocate(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, a store.Account, lines []AllocationLine, at time.Time) (store.JournalEntry, error) {
	if len(lines) == 0 {
		return store.JournalEntry{}, nil
	}
	ff, total, err := checkAllocation(ctx, q, userID, a, lines)
	if err != nil {
		return store.JournalEntry{}, err
	}
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ALLOCATION", OccurredAt: at})
	if err != nil {
		return store.JournalEntry{}, err
	}
	_, cell, err := post(ctx, q, j, a, &ff, -total)
	if err != nil {
		return store.JournalEntry{}, err
	}
	if cell != nil && *cell < 0 {
		return store.JournalEntry{}, ErrInsufficientFunds
	}
	for i := range lines {
		if _, _, err := post(ctx, q, j, a, &lines[i].EnvelopeID, lines[i].AmountMinor); err != nil {
			return store.JournalEntry{}, err
		}
	}
	return j, nil
}

// LastAllocation is the allocation that "Repeat last" pre-fills from. JournalID is uuid.Nil and Lines
// empty when the account has none in force.
type LastAllocation struct {
	JournalID  uuid.UUID
	OccurredAt time.Time
	Lines      []AllocationLine
}

// LastAllocation returns the newest allocation of the account that is not voided (FR-TRF-07). An amended
// allocation counts through its newest version, and Budgets archived since are left out.
func (s *Service) LastAllocation(ctx context.Context, userID, accountID uuid.UUID) (LastAllocation, error) {
	q := store.New(s.pool)
	if _, err := q.GetAccount(ctx, store.GetAccountParams{UserID: userID, ID: accountID}); errors.Is(err, pgx.ErrNoRows) {
		return LastAllocation{}, ErrNotFound
	} else if err != nil {
		return LastAllocation{}, fmt.Errorf("ledger: last allocation: get account: %w", err)
	}
	out := LastAllocation{Lines: []AllocationLine{}}
	j, err := q.GetLastAllocation(ctx, store.GetLastAllocationParams{UserID: userID, AccountID: accountID})
	if errors.Is(err, pgx.ErrNoRows) {
		return out, nil
	}
	if err != nil {
		return LastAllocation{}, fmt.Errorf("ledger: last allocation: %w", err)
	}
	rows, err := q.ListAllocationLines(ctx, store.ListAllocationLinesParams{UserID: userID, JournalID: j.ID})
	if err != nil {
		return LastAllocation{}, fmt.Errorf("ledger: last allocation: list lines: %w", err)
	}
	out.JournalID, out.OccurredAt = j.ID, j.OccurredAt
	for _, r := range rows {
		out.Lines = append(out.Lines, AllocationLine{EnvelopeID: r.EnvelopeID, AmountMinor: r.AmountMinor})
	}
	return out, nil
}
