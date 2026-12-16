package ledger

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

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
