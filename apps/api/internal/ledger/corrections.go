package ledger

import (
	"context"
	"errors"
	"fmt"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// JournalDetail is one journal with its links to the corrections around it (FR-TXN-08).
type JournalDetail struct {
	Journal
	CategoryID                                  *uuid.UUID
	RecurringItemID                             *uuid.UUID
	CreatedAt                                   time.Time
	ReversedAt                                  *time.Time
	ReversalOf, ReversedBy, AmendsID, AmendedBy *uuid.UUID
}

func newDetail(j store.JournalEntry, postings []Posting) JournalDetail {
	return JournalDetail{
		Journal:    Journal{ID: j.ID, Type: j.Type, OccurredAt: j.OccurredAt, Note: j.Note, FxRate: fxRateText(j.FxRate), Postings: postings},
		CategoryID: j.CategoryID, RecurringItemID: j.RecurringItemID, CreatedAt: j.CreatedAt, ReversedAt: j.ReversedAt, ReversalOf: j.ReversalOf, AmendsID: j.AmendsID,
	}
}

// Get returns a journal of the user. It takes no lock: postings never change.
func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (JournalDetail, error) {
	q := store.New(s.pool)
	j, postings, err := readJournal(ctx, q, userID, id)
	if err != nil {
		return JournalDetail{}, fmt.Errorf("ledger: get journal: %w", err)
	}
	d := newDetail(j, postings)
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

// fxRateText is the canonical decimal of a stored rate, nil when the journal has none.
func fxRateText(n pgtype.Numeric) *string {
	v, err := n.Value()
	str, ok := v.(string)
	if err != nil || !ok {
		return nil
	}
	r, err := fx.ParseRate(str)
	if err != nil {
		return nil
	}
	out := r.String()
	return &out
}

// EditInput is what PATCH may change in place (FR-TXN-05, BR-09). A field is touched only when its Set flag is
// on; a nil Note or CategoryID with the flag on clears it.
type EditInput struct {
	Note        *string
	SetNote     bool
	CategoryID  *uuid.UUID
	SetCategory bool
}

// SetNote edits the note of a journal in place; an empty or nil note clears it.
func (s *Service) SetNote(ctx context.Context, userID, id uuid.UUID, note *string) (JournalDetail, error) {
	return s.Edit(ctx, userID, id, EditInput{Note: note, SetNote: true})
}

// Edit changes the note and the category of a journal in one transaction, without an account lock
// (neither feeds a balance). Only a live INCOME or EXPENSE journal takes a category (BR-09, BR-10).
func (s *Service) Edit(ctx context.Context, userID, id uuid.UUID, in EditInput) (JournalDetail, error) {
	note, code := trimNote(in.Note)
	if in.SetNote && code != "" {
		return JournalDetail{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "note", Code: code}}}
	}
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		j, err := q.GetJournal(ctx, store.GetJournalParams{UserID: userID, ID: id})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrJournalNotFound
		}
		if err != nil {
			return fmt.Errorf("get journal: %w", err)
		}
		if in.SetCategory {
			switch {
			case j.Type != "INCOME" && j.Type != "EXPENSE":
				return &auth.ValidationError{Fields: []auth.FieldError{{Field: "categoryId", Code: "NOT_ALLOWED"}}}
			case j.ReversedAt != nil: // voided or amended away: its reversal copied the category, the pair must stay equal
				return ErrNotReversible
			}
			if err := category.Check(ctx, q, in.CategoryID, j.Type, "categoryId"); err != nil {
				return err
			}
			if _, err := q.SetJournalCategory(ctx, store.SetJournalCategoryParams{UserID: userID, ID: id, CategoryID: in.CategoryID}); err != nil {
				return fmt.Errorf("set category: %w", err)
			}
		}
		if in.SetNote {
			if _, err := q.SetJournalNote(ctx, store.SetJournalNoteParams{UserID: userID, ID: id, Note: note}); err != nil {
				return fmt.Errorf("set note: %w", err)
			}
		}
		return nil
	})
	if err != nil {
		return JournalDetail{}, fmt.Errorf("ledger: edit journal: %w", err)
	}
	return s.Get(ctx, userID, id)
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

// AmendInput is the corrected journal in full. Its type is the original's, which decides the ids.
type AmendInput struct {
	AccountID, EnvelopeID         *uuid.UUID // INCOME and EXPENSE; AccountID also ENVELOPE_TRANSFER
	FromAccountID, FromEnvelopeID *uuid.UUID // transfers
	ToAccountID, ToEnvelopeID     *uuid.UUID
	AmountMinor                   int64 // for FX_TRANSFER the amount that leaves the source
	AmountInMinor                 int64 // FX_TRANSFER only: the amount that arrives in the target
	OccurredAt                    time.Time
	Note                          *string
	CategoryID                    *uuid.UUID       // INCOME and EXPENSE; absent keeps the original's category
	Lines                         []AllocationLine // ALLOCATION only, as in POST /allocations
}

// amendIDs lists, per amendable type, the ids it needs and the ones it may also take.
var amendIDs = map[string]struct{ required, optional []string }{
	"INCOME":            {required: []string{"accountId"}},
	"EXPENSE":           {required: []string{"accountId"}, optional: []string{"envelopeId"}},
	"ENVELOPE_TRANSFER": {required: []string{"accountId", "fromEnvelopeId", "toEnvelopeId"}},
	"ACCOUNT_TRANSFER":  {required: []string{"fromAccountId", "toAccountId"}, optional: []string{"fromEnvelopeId", "toEnvelopeId"}},
	"ALLOCATION":        {required: []string{"accountId"}},
	"FX_TRANSFER":       {required: []string{"fromAccountId", "toAccountId", "amountInMinor"}, optional: []string{"fromEnvelopeId", "toEnvelopeId"}},
}

// Amend corrects a journal: its reversal and a new journal with amends_id, in one transaction (BR-07).
// Balances are judged on the net of the two.
func (s *Service) Amend(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in AmendInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		orig, postings, err := readJournal(ctx, q, userID, id)
		if err != nil {
			return TransferResult{}, err
		}
		if err := reversible(orig); err != nil {
			return TransferResult{}, err
		}
		if _, ok := amendIDs[orig.Type]; !ok {
			return TransferResult{}, ErrNotReversible
		}
		in, err := s.validateAmend(orig.Type, in)
		if err != nil {
			return TransferResult{}, err
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return TransferResult{}, err
		}
		// One lock statement for the old and the new accounts keeps the ascending id order (ADR-0006).
		ids := accountIDs(postings)
		for _, p := range []*uuid.UUID{in.AccountID, in.FromAccountID, in.ToAccountID} {
			if p != nil {
				ids = append(ids, *p)
			}
		}
		accts, err := lockByID(ctx, q, userID, ids)
		if err != nil {
			return TransferResult{}, err
		}
		rev, err := reversal(ctx, q, userID, demo, orig, postings, accts)
		if err != nil {
			return TransferResult{}, err
		}
		lines, err := amendLines(ctx, q, userID, orig.Type, accts, in)
		if err != nil {
			return TransferResult{}, err
		}
		cat := orig.CategoryID
		if in.CategoryID != nil {
			if err := category.Check(ctx, q, in.CategoryID, orig.Type, "categoryId"); err != nil {
				return TransferResult{}, err
			}
			cat = in.CategoryID
		}
		var plan *fxPlan
		insert := store.InsertJournalParams{UserID: userID, Type: orig.Type, OccurredAt: in.OccurredAt, Note: in.Note, AmendsID: &orig.ID, CategoryID: cat}
		if orig.Type == "FX_TRANSFER" {
			p, err := s.planFx(ctx, q, accts[*in.FromAccountID], accts[*in.ToAccountID], in.AmountMinor, in.AmountInMinor, in.OccurredAt)
			if err != nil {
				return TransferResult{}, err
			}
			plan, insert.FxRate = &p, &p.implied
		}
		j, err := insertJournal(ctx, q, demo, insert)
		if err != nil {
			return TransferResult{}, err
		}
		out, err := write(ctx, q, userID, rev, draft{j, lines})
		if err != nil {
			return TransferResult{}, err
		}
		if plan != nil {
			plan.apply(&out)
		}
		// Allocate's rule on the net: the reversal gave the old total back before the new one was taken.
		if orig.Type == "ALLOCATION" {
			for _, c := range out.Cells {
				if c.EnvelopeID == *lines[0].envelopeID && c.AccountID == lines[0].acct.ID && c.BalanceMinor < 0 {
					return TransferResult{}, ErrInsufficientFunds
				}
			}
		}
		return out, nil
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: amend: %w", err)
	}
	return res, nil
}

// validateAmend checks which ids the type takes, then the fields every journal shares.
func (s *Service) validateAmend(typ string, in AmendInput) (AmendInput, error) {
	var fields []auth.FieldError
	want := amendIDs[typ]
	for _, f := range []struct {
		name string
		id   *uuid.UUID
	}{
		{"accountId", in.AccountID}, {"envelopeId", in.EnvelopeID},
		{"fromAccountId", in.FromAccountID}, {"fromEnvelopeId", in.FromEnvelopeID},
		{"toAccountId", in.ToAccountID}, {"toEnvelopeId", in.ToEnvelopeID},
	} {
		switch required := slices.Contains(want.required, f.name); {
		case f.id == nil && required:
			fields = append(fields, auth.FieldError{Field: f.name, Code: "REQUIRED"})
		case f.id != nil && !required && !slices.Contains(want.optional, f.name):
			fields = append(fields, auth.FieldError{Field: f.name, Code: "NOT_ALLOWED"})
		}
	}
	if in.CategoryID != nil && typ != "INCOME" && typ != "EXPENSE" {
		fields = append(fields, auth.FieldError{Field: "categoryId", Code: "NOT_ALLOWED"})
	}
	amount := in.AmountMinor
	switch needsIn := slices.Contains(want.required, "amountInMinor"); {
	case needsIn && in.AmountInMinor == 0:
		fields = append(fields, auth.FieldError{Field: "amountInMinor", Code: "REQUIRED"})
	case !needsIn && in.AmountInMinor != 0:
		fields = append(fields, auth.FieldError{Field: "amountInMinor", Code: "NOT_ALLOWED"})
	}
	switch {
	case typ != "ALLOCATION" && len(in.Lines) > 0:
		fields = append(fields, auth.FieldError{Field: "lines", Code: "NOT_ALLOWED"})
	case typ == "ALLOCATION":
		if amount != 0 {
			fields = append(fields, auth.FieldError{Field: "amountMinor", Code: "NOT_ALLOWED"})
		}
		fields = append(fields, allocationFields(in.Lines)...)
		amount = 1 // the total comes from the lines; only the date and the note are left for validate
	}
	if len(fields) > 0 {
		return in, &auth.ValidationError{Fields: fields}
	}
	if typ == "FX_TRANSFER" {
		v, err := s.validateFx(FxTransferInput{AmountOutMinor: in.AmountMinor, AmountInMinor: in.AmountInMinor, OccurredAt: in.OccurredAt, Note: in.Note})
		in.Note = v.Note
		return in, err
	}
	v, err := s.validate(typ, EntryInput{AmountMinor: amount, OccurredAt: in.OccurredAt, Note: in.Note})
	if err != nil {
		return in, err
	}
	in.Note = v.Note
	return in, nil
}

// amendLines builds the replacement with the posting rules of its type. validateAmend has checked
// that the ids it dereferences are there, and accts holds every account named.
func amendLines(ctx context.Context, q *store.Queries, userID uuid.UUID, typ string, accts map[uuid.UUID]store.Account, in AmendInput) ([]line, error) {
	switch typ {
	case "ENVELOPE_TRANSFER":
		if *in.FromEnvelopeID == *in.ToEnvelopeID {
			return nil, ErrSameSourceAndTarget
		}
		return envelopeTransferLines(ctx, q, userID, accts[*in.AccountID], EnvelopeTransferInput{
			FromEnvelopeID: *in.FromEnvelopeID, ToEnvelopeID: *in.ToEnvelopeID, AmountMinor: in.AmountMinor,
		})
	case "ACCOUNT_TRANSFER":
		if *in.FromAccountID == *in.ToAccountID {
			return nil, ErrSameSourceAndTarget
		}
		return accountTransferLines(ctx, q, userID, accts[*in.FromAccountID], accts[*in.ToAccountID], AccountTransferInput{
			FromEnvelopeID: in.FromEnvelopeID, ToEnvelopeID: in.ToEnvelopeID, AmountMinor: in.AmountMinor,
		})
	case "ALLOCATION":
		return allocationDraftLines(ctx, q, userID, accts[*in.AccountID], in.Lines)
	case "FX_TRANSFER":
		if *in.FromAccountID == *in.ToAccountID {
			return nil, ErrSameSourceAndTarget
		}
		from, to := accts[*in.FromAccountID], accts[*in.ToAccountID]
		fromEnv, err := envelopeFor(ctx, q, userID, from, in.FromEnvelopeID)
		if err != nil {
			return nil, err
		}
		toEnv, err := envelopeFor(ctx, q, userID, to, in.ToEnvelopeID)
		if err != nil {
			return nil, err
		}
		return []line{{from, fromEnv, -in.AmountMinor}, {to, toEnv, in.AmountInMinor}}, nil
	default:
		return entryLines(ctx, q, userID, typ, accts[*in.AccountID], EntryInput{EnvelopeID: in.EnvelopeID, AmountMinor: in.AmountMinor})
	}
}

// AdjustInput is what the account really holds.
type AdjustInput struct {
	BalanceMinor int64
	Note         *string
}

// Adjust posts the difference to the real balance as an ADJUSTMENT, on Free Funds or the tracking
// account (BR-08). The difference is taken under the account lock, at the time of the request.
func (s *Service) Adjust(ctx context.Context, userID uuid.UUID, key idempotency.Key, accountID uuid.UUID, in AdjustInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		var fields []auth.FieldError
		if in.BalanceMinor < 0 || in.BalanceMinor > MaxAmountMinor {
			fields = append(fields, auth.FieldError{Field: "balanceMinor", Code: "INVALID"})
		}
		note, code := trimNote(in.Note)
		if code != "" {
			fields = append(fields, auth.FieldError{Field: "note", Code: code})
		}
		if len(fields) > 0 {
			return TransferResult{}, &auth.ValidationError{Fields: fields}
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return TransferResult{}, err
		}
		acct, err := lockLeaf(ctx, q, userID, accountID)
		if err != nil {
			return TransferResult{}, err
		}
		diff := in.BalanceMinor - acct.BalanceMinor
		if diff == 0 {
			return TransferResult{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "balanceMinor", Code: "UNCHANGED"}}}
		}
		envelopeID, err := envelopeFor(ctx, q, userID, acct, nil)
		if err != nil {
			return TransferResult{}, err
		}
		j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ADJUSTMENT", OccurredAt: s.clock(), Note: note})
		if err != nil {
			return TransferResult{}, err
		}
		return write(ctx, q, userID, draft{j, []line{{acct, envelopeID, diff}}})
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: adjust: %w", err)
	}
	return res, nil
}

// reversible refuses what BR-06 excludes, and an asset sale, whose mirror would not bring the units back
// (ADR-0040). MarkJournalReversed settles the race between two requests.
func reversible(j store.JournalEntry) error {
	if j.Type == "REVERSAL" || j.Type == "OPENING_BALANCE" || j.Type == "ASSET_SALE" {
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
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "REVERSAL", OccurredAt: orig.OccurredAt, ReversalOf: &orig.ID, CategoryID: orig.CategoryID})
	if err != nil {
		return draft{}, err
	}
	return draft{j, lines}, nil
}

// readJournal reads a journal of the user with its postings in the order they were written.
func readJournal(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (store.JournalEntry, []Posting, error) {
	j, err := q.GetJournal(ctx, store.GetJournalParams{UserID: userID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return store.JournalEntry{}, nil, ErrJournalNotFound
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
