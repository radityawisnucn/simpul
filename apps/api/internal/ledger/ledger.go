// Package ledger is the only writer of journals, postings, account balances and cells (BR-02).
// Every write holds FOR UPDATE locks on its accounts in ascending id order (ADR-0006) and runs in
// one transaction. Lock order: idempotency key, user row (demo only), accounts, then plain reads.
package ledger

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// MaxAmountMinor is the spec limit for an opening balance (FR-ONB-13), used for every amount.
	// shortcut: balances are not capped (about nine million maximal postings overflow one), add a check if use nears that.
	MaxAmountMinor = 999_999_999_999

	// WarningCellOverspent is returned when an expense leaves its cell below zero (TXN-02).
	WarningCellOverspent = "CELL_OVERSPENT"

	// WarningFxRateDeviation is returned when an FX transfer's implied rate is more than 5% off the reference (BR-33).
	WarningFxRateDeviation = "FX_RATE_DEVIATION"

	maxNoteLen = 140
)

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
	log   *slog.Logger
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock, log: slog.New(slog.DiscardHandler)}
}

// WithLogger sets where Reconcile reports; without it the report is dropped.
func (s *Service) WithLogger(l *slog.Logger) *Service {
	s.log = l
	return s
}

// EntryInput is an income or an expense. EnvelopeID is for expenses on a budgeted account only;
// without it the money comes from Free Funds.
type EntryInput struct {
	AccountID   uuid.UUID
	EnvelopeID  *uuid.UUID
	AmountMinor int64
	OccurredAt  time.Time
	Note        *string
	CategoryID  *uuid.UUID // INCOME or EXPENSE category (BR-10); an expense on a Budget defaults to the Budget's

	RecurringItemID *uuid.UUID // set by recurring settle only (FR-REC-03)
	EnteredAt       *time.Time // set by the demo's sample data only (ADR-0038); nil is now
}

type Posting struct {
	AccountID   uuid.UUID
	EnvelopeID  *uuid.UUID
	AmountMinor int64
	Currency    string
}

type Journal struct {
	ID         uuid.UUID
	Type       string
	OccurredAt time.Time
	Note       *string
	FxRate     *string // implied IDR per USD, FX_TRANSFER only
	Postings   []Posting
}

type AccountBalance struct {
	ID           uuid.UUID
	BalanceMinor int64
}

type CellBalance struct {
	AccountID    uuid.UUID
	EnvelopeID   uuid.UUID
	BalanceMinor int64
}

// Result is stored as the idempotent response, so it holds only what a replay must repeat.
type Result struct {
	Journal  Journal
	Account  AccountBalance
	Cell     *CellBalance // nil on a tracking account
	Warnings []string
}

// Income adds money to the account's Free Funds cell, or to a tracking account (BR-04).
func (s *Service) Income(ctx context.Context, userID uuid.UUID, key idempotency.Key, in EntryInput) (Result, error) {
	return s.entry(ctx, userID, key, "INCOME", in)
}

// Expense takes money from a cell of the account, Free Funds when no envelope is given (BR-04).
func (s *Service) Expense(ctx context.Context, userID uuid.UUID, key idempotency.Key, in EntryInput) (Result, error) {
	return s.entry(ctx, userID, key, "EXPENSE", in)
}

func (s *Service) entry(ctx context.Context, userID uuid.UUID, key idempotency.Key, typ string, in EntryInput) (Result, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (Result, error) {
		return s.EntryTx(ctx, q, userID, typ, in, nil)
	})
	if err != nil {
		return Result{}, fmt.Errorf("ledger: %s: %w", strings.ToLower(typ), err)
	}
	return res, nil
}

// EntryTx is Income, Expense or an ASSET_SALE (typ), which posts like an income (ADR-0040), inside the caller's transaction, which must roll back on any error and
// start with the idempotency key (idempotency.Run). locked, when set, runs once the account row is locked and
// before anything is written: it is where a caller takes its own row lock, after the account's (ADR-0006).
func (s *Service) EntryTx(ctx context.Context, q *store.Queries, userID uuid.UUID, typ string, in EntryInput, locked func(store.Account) error) (Result, error) {
	// Validated inside Run, so a stored key answers first: a replay must not fail on a moved clock.
	in, err := s.validate(typ, in)
	if err != nil {
		return Result{}, err
	}
	demo, err := begin(ctx, q, userID)
	if err != nil {
		return Result{}, err
	}
	acct, err := lockLeaf(ctx, q, userID, in.AccountID)
	if err != nil {
		return Result{}, err
	}
	if locked != nil {
		if err := locked(acct); err != nil {
			return Result{}, err
		}
	}
	lines, err := entryLines(ctx, q, userID, typ, acct, in)
	if err != nil {
		return Result{}, err
	}
	cat, err := entryCategory(ctx, q, userID, typ, in.CategoryID, lines[0].envelopeID)
	if err != nil {
		return Result{}, err
	}
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{
		UserID: userID, Type: typ, OccurredAt: in.OccurredAt, Note: in.Note, CategoryID: cat, RecurringItemID: in.RecurringItemID, CreatedAt: in.EnteredAt,
	})
	if err != nil {
		return Result{}, err
	}
	w, err := write(ctx, q, userID, draft{j, lines})
	if err != nil {
		return Result{}, err
	}
	res := Result{Journal: w.Journal, Account: w.Accounts[0], Warnings: w.Warnings}
	if len(w.Cells) == 1 {
		res.Cell = &w.Cells[0]
	}
	return res, nil
}

// DetailTx reads a journal of the user inside the caller's transaction.
func DetailTx(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (JournalDetail, error) {
	j, postings, err := readJournal(ctx, q, userID, id)
	if err != nil {
		return JournalDetail{}, err
	}
	return newDetail(j, postings), nil
}

// entryCategory applies BR-10: the requested category must be of the journal's type, and an expense
// without one takes the default category of its Budget.
func entryCategory(ctx context.Context, q *store.Queries, userID uuid.UUID, typ string, requested, envelopeID *uuid.UUID) (*uuid.UUID, error) {
	if err := category.Check(ctx, q, requested, typ, "categoryId"); err != nil {
		return nil, err
	}
	if requested != nil || typ != "EXPENSE" || envelopeID == nil {
		return requested, nil
	}
	e, err := q.GetEnvelope(ctx, store.GetEnvelopeParams{UserID: userID, ID: *envelopeID})
	if err != nil {
		return nil, fmt.Errorf("get envelope: %w", err)
	}
	return e.DefaultCategoryID, nil
}

// entryLines is the single posting of an income or an expense (BR-04).
func entryLines(ctx context.Context, q *store.Queries, userID uuid.UUID, typ string, acct store.Account, in EntryInput) ([]line, error) {
	envelopeID, err := envelopeFor(ctx, q, userID, acct, in.EnvelopeID)
	if err != nil {
		return nil, err
	}
	amount := in.AmountMinor
	if typ == "EXPENSE" {
		amount = -amount
	}
	return []line{{acct, envelopeID, amount}}, nil
}

// validate checks everything that needs no database and returns the normalised input (BR-01, BR-05).
func (s *Service) validate(typ string, in EntryInput) (EntryInput, error) {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }

	if in.AmountMinor < 1 || in.AmountMinor > MaxAmountMinor {
		bad("amountMinor", "INVALID")
	}
	if s.outsideWindow(in.OccurredAt) {
		bad("occurredAt", "INVALID")
	}
	note, code := trimNote(in.Note)
	if code != "" {
		bad("note", code)
	}
	in.Note = note
	if (typ == "INCOME" || typ == "ASSET_SALE") && in.EnvelopeID != nil {
		bad("envelopeId", "NOT_ALLOWED")
	}
	if len(fields) > 0 {
		return in, &auth.ValidationError{Fields: fields}
	}
	return in, nil
}

// outsideWindow is BR-05: a journal lies between five years ago and five minutes ahead.
func (s *Service) outsideWindow(at time.Time) bool {
	now := s.clock()
	return at.Before(now.AddDate(-5, 0, 0)) || at.After(now.Add(5*time.Minute))
}

// trimNote trims a note and drops an empty one. code is the field error when the note is refused:
// too long (BR-05), or a NUL byte, which Postgres cannot store in text.
func trimNote(note *string) (trimmed *string, code string) {
	if note == nil {
		return nil, ""
	}
	n := strings.TrimSpace(*note)
	switch {
	case strings.ContainsRune(n, 0):
		return note, "INVALID"
	case utf8.RuneCountInString(n) > maxNoteLen:
		return note, "TOO_LONG"
	case n == "":
		return nil, ""
	}
	return &n, ""
}

// lockLeaf locks one account and checks it can take postings: active, and no active Pockets (INV-9).
func lockLeaf(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (store.Account, error) {
	rows, err := lockLeaves(ctx, q, userID, id)
	if err != nil {
		return store.Account{}, err
	}
	return rows[0], nil
}

// lockLeaves locks all ids in one statement, so the locks are taken in ascending id order (ADR-0006),
// and returns the accounts in the order of ids, each checked as lockLeaf describes.
func lockLeaves(ctx context.Context, q *store.Queries, userID uuid.UUID, ids ...uuid.UUID) ([]store.Account, error) {
	rows, err := q.LockAccountsByID(ctx, store.LockAccountsByIDParams{UserID: userID, Ids: ids})
	if err != nil {
		return nil, fmt.Errorf("lock accounts: %w", err)
	}
	byID := make(map[uuid.UUID]store.Account, len(rows))
	for _, a := range rows {
		byID[a.ID] = a
	}
	out := make([]store.Account, len(ids))
	for i, id := range ids {
		a, ok := byID[id]
		if !ok {
			return nil, ErrNotFound
		}
		if a.IsArchived {
			return nil, ErrArchived
		}
		has, err := q.AccountHasActivePockets(ctx, store.AccountHasActivePocketsParams{UserID: userID, ParentAccountID: &a.ID})
		if err != nil {
			return nil, fmt.Errorf("check pockets: %w", err)
		}
		if has {
			return nil, ErrAccountHasPockets
		}
		out[i] = a
	}
	return out, nil
}

// envelopeFor picks the envelope of a posting (INV-5): none on a tracking account, Free Funds by
// default on a budgeted one. It reads is_archived after the account lock, which is what keeps a
// Budget from being archived under a posting in flight (the archive holds every account lock).
func envelopeFor(ctx context.Context, q *store.Queries, userID uuid.UUID, a store.Account, requested *uuid.UUID) (*uuid.UUID, error) {
	if !a.IsBudgeted {
		if requested != nil {
			return nil, ErrEnvelopeNotAllowed
		}
		return nil, nil
	}
	if requested == nil {
		id, err := q.GetFreeFundsID(ctx, userID)
		if err != nil {
			return nil, fmt.Errorf("get free funds: %w", err)
		}
		return &id, nil
	}
	e, err := q.GetEnvelope(ctx, store.GetEnvelopeParams{UserID: userID, ID: *requested})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, ErrNotFound
	}
	if err != nil {
		return nil, fmt.Errorf("get envelope: %w", err)
	}
	if e.IsArchived {
		return nil, ErrArchived
	}
	return &e.ID, nil
}
