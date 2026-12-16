package ledger

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// JournalDetail is one journal with its links to the corrections around it (FR-TXN-08).
type JournalDetail struct {
	Journal
	CreatedAt                                   time.Time
	ReversedAt                                  *time.Time
	ReversalOf, ReversedBy, AmendsID, AmendedBy *uuid.UUID
}

// Get returns a journal of the user. It takes no lock: postings never change.
func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (JournalDetail, error) {
	q := store.New(s.pool)
	j, postings, err := readJournal(ctx, q, userID, id)
	if err != nil {
		return JournalDetail{}, fmt.Errorf("ledger: get journal: %w", err)
	}
	d := JournalDetail{
		Journal:   Journal{ID: j.ID, Type: j.Type, OccurredAt: j.OccurredAt, Note: j.Note, Postings: postings},
		CreatedAt: j.CreatedAt, ReversedAt: j.ReversedAt, ReversalOf: j.ReversalOf, AmendsID: j.AmendsID,
	}
	linked, err := q.ListCorrections(ctx, store.ListCorrectionsParams{UserID: userID, ID: id})
	if err != nil {
		return JournalDetail{}, fmt.Errorf("ledger: get journal: list corrections: %w", err)
	}
	for _, l := range linked {
		if l.ReversalOf != nil && *l.ReversalOf == id {
			d.ReversedBy = &l.ID
		}
		if l.AmendsID != nil && *l.AmendsID == id {
			d.AmendedBy = &l.ID
		}
	}
	return d, nil
}

// Reverse voids a journal: a REVERSAL mirrors every posting at the original occurred_at (BR-06).
func (s *Service) Reverse(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		orig, postings, err := readJournal(ctx, q, userID, id)
		if err != nil {
			return TransferResult{}, err
		}
		if err := reversible(orig); err != nil {
			return TransferResult{}, err
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return TransferResult{}, err
		}
		accts, err := lockByID(ctx, q, userID, accountIDs(postings))
		if err != nil {
			return TransferResult{}, err
		}
		rev, err := reversal(ctx, q, userID, demo, orig, postings, accts)
		if err != nil {
			return TransferResult{}, err
		}
		return write(ctx, q, userID, rev)
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: reverse: %w", err)
	}
	return res, nil
}

// reversible refuses what BR-06 excludes. MarkJournalReversed settles the race between two requests.
func reversible(j store.JournalEntry) error {
	if j.Type == "REVERSAL" || j.Type == "OPENING_BALANCE" {
		return ErrNotReversible
	}
	if j.ReversedAt != nil {
		return ErrAlreadyReversed
	}
	return nil
}

func accountIDs(postings []Posting) []uuid.UUID {
	ids := make([]uuid.UUID, len(postings))
	for i, p := range postings {
		ids[i] = p.AccountID
	}
	return ids
}

// lockByID is lockLeaves for a caller that looks the accounts up by id.
func lockByID(ctx context.Context, q *store.Queries, userID uuid.UUID, ids []uuid.UUID) (map[uuid.UUID]store.Account, error) {
	rows, err := lockLeaves(ctx, q, userID, ids...)
	if err != nil {
		return nil, err
	}
	byID := make(map[uuid.UUID]store.Account, len(rows))
	for _, a := range rows {
		byID[a.ID] = a
	}
	return byID, nil
}

// reversal marks the original as reversed and drafts its mirror. The caller holds the account locks.
func reversal(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, orig store.JournalEntry, postings []Posting, accts map[uuid.UUID]store.Account) (draft, error) {
	n, err := q.MarkJournalReversed(ctx, store.MarkJournalReversedParams{UserID: userID, ID: orig.ID})
	if err != nil {
		return draft{}, fmt.Errorf("mark reversed: %w", err)
	}
	if n == 0 {
		return draft{}, ErrAlreadyReversed
	}
	lines := make([]line, len(postings))
	for i, p := range postings {
		a := accts[p.AccountID]
		// An account that changed isBudgeted since cannot take the mirror: its cells would not add up (INV-5).
		if a.IsBudgeted != (p.EnvelopeID != nil) {
			return draft{}, ErrNotReversible
		}
		if p.EnvelopeID != nil {
			if _, err := envelopeFor(ctx, q, userID, a, p.EnvelopeID); err != nil {
				return draft{}, err
			}
		}
		lines[i] = line{a, p.EnvelopeID, -p.AmountMinor}
	}
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "REVERSAL", OccurredAt: orig.OccurredAt, ReversalOf: &orig.ID})
	if err != nil {
		return draft{}, err
	}
	return draft{j, lines}, nil
}

// readJournal reads a journal of the user with its postings in the order they were written.
func readJournal(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (store.JournalEntry, []Posting, error) {
	j, err := q.GetJournal(ctx, store.GetJournalParams{UserID: userID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return store.JournalEntry{}, nil, ErrNotFound
	}
	if err != nil {
		return store.JournalEntry{}, nil, fmt.Errorf("get journal: %w", err)
	}
	rows, err := q.ListPostings(ctx, store.ListPostingsParams{UserID: userID, JournalID: id})
	if err != nil {
		return store.JournalEntry{}, nil, fmt.Errorf("list postings: %w", err)
	}
	postings := make([]Posting, len(rows))
	for i, p := range rows {
		postings[i] = Posting{AccountID: p.AccountID, EnvelopeID: p.EnvelopeID, AmountMinor: p.AmountMinor, Currency: p.Currency}
	}
	return j, postings, nil
}
