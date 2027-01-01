package recurring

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
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// BR-41.
	LimitUser = 50
	LimitDemo = 25

	maxNameLen = 60
	maxNoteLen = 140
	// An anchor may lie this far back: older ones would list years of overdue occurrences.
	maxAnchorAge = time.Hour * 24 * 366
)

var (
	ErrNotFound     = errors.New("recurring item not found")
	ErrLimitReached = errors.New("recurring item limit reached")
	ErrPaused       = errors.New("recurring item is paused")
	// ErrChanged means another request edited or settled the item between the read and the lock.
	ErrChanged = errors.New("recurring item changed")
)

type Item struct {
	ID            uuid.UUID
	Kind          string // EXPENSE or INCOME
	Name          string
	AmountMinor   int64
	Currency      string
	AccountID     uuid.UUID
	EnvelopeID    *uuid.UUID
	CategoryID    *uuid.UUID
	Cycle         Cycle
	AnchorDate    time.Time
	NextDueDate   time.Time
	IsActive      bool
	Note          *string
	LastSettledAt *time.Time
	CreatedAt     time.Time

	DaysUntilDue           *int   // nil when paused; negative when overdue
	MonthlyEquivalentMinor *int64 // BR-34; nil outside the base currency
}

type List struct {
	Items             []Item
	Currency          string // the base currency
	MonthlyTotalMinor int64  // active EXPENSE items in the base currency
	ExcludesForeign   bool   // an active EXPENSE item in another currency is not in the total
}

type CreateInput struct {
	Kind        string
	Name        string
	AmountMinor int64
	AccountID   uuid.UUID
	EnvelopeID  *uuid.UUID // EXPENSE on a budgeted account only
	CategoryID  *uuid.UUID // of the item's kind (BR-10)
	Cycle       Cycle
	AnchorDate  time.Time
	Note        *string
}

// UpdateInput changes only what is set; a Set flag with a nil value clears the field. The kind never changes.
type UpdateInput struct {
	Name        *string
	AmountMinor *int64
	AccountID   *uuid.UUID
	EnvelopeID  *uuid.UUID
	SetEnvelope bool
	CategoryID  *uuid.UUID
	SetCategory bool
	Cycle       *Cycle
	AnchorDate  *time.Time
	Note        *string
	SetNote     bool
	IsActive    *bool
}

// SettleInput defaults to the item's amount and now.
type SettleInput struct {
	AmountMinor *int64
	OccurredAt  time.Time
}

type Service struct {
	pool   *pgxpool.Pool
	ledger *ledger.Service
	clock  func() time.Time
}

func NewService(pool *pgxpool.Pool, l *ledger.Service, clock func() time.Time) *Service {
	return &Service{pool: pool, ledger: l, clock: clock}
}

// calendar is what the figures need from the user: the base currency and today in their timezone.
type calendar struct {
	currency string
	today    time.Time
	demo     bool
}

func (s *Service) calendarOf(ctx context.Context, q *store.Queries, userID uuid.UUID) (calendar, error) {
	return calendarAt(ctx, q, userID, s.clock())
}

func calendarAt(ctx context.Context, q *store.Queries, userID uuid.UUID, now time.Time) (calendar, error) {
	u, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return calendar{}, fmt.Errorf("get user: %w", err)
	}
	loc, err := time.LoadLocation(u.Timezone)
	if err != nil {
		return calendar{}, fmt.Errorf("load timezone: %w", err)
	}
	return calendar{currency: u.BaseCurrency, today: budget.LocalDate(now, loc), demo: u.IsDemo}, nil
}

func toItem(r store.RecurringItem, cal calendar) Item {
	it := Item{
		ID: r.ID, Kind: r.Kind, Name: r.Name, AmountMinor: r.AmountMinor, Currency: r.Currency, AccountID: r.AccountID,
		EnvelopeID: r.EnvelopeID, CategoryID: r.CategoryID, Cycle: Cycle(r.Cycle), AnchorDate: r.AnchorDate.Time,
		NextDueDate: r.NextDueDate.Time, IsActive: r.IsActive, Note: r.Note, LastSettledAt: r.LastSettledAt, CreatedAt: r.CreatedAt,
	}
	if r.IsActive {
		days := int(r.NextDueDate.Time.Sub(cal.today).Hours() / 24)
		it.DaysUntilDue = &days
	}
	if r.Currency == cal.currency {
		m := MonthlyEquivalent(r.AmountMinor, it.Cycle)
		it.MonthlyEquivalentMinor = &m
	}
	return it
}

func date(t time.Time) pgtype.Date { return pgtype.Date{Time: t, Valid: true} }

// List returns the user's items, active ones first, with the monthly total of the active bills (FR-REC-02).
func (s *Service) List(ctx context.Context, userID uuid.UUID) (List, error) {
	q := store.New(s.pool)
	cal, err := s.calendarOf(ctx, q, userID)
	if err != nil {
		return List{}, fmt.Errorf("recurring: list: %w", err)
	}
	rows, err := q.ListRecurringItems(ctx, userID)
	if err != nil {
		return List{}, fmt.Errorf("recurring: list: %w", err)
	}
	out := List{Items: make([]Item, len(rows)), Currency: cal.currency}
	for i, r := range rows {
		out.Items[i] = toItem(r, cal)
		if !r.IsActive || r.Kind != "EXPENSE" {
			continue
		}
		if m := out.Items[i].MonthlyEquivalentMinor; m != nil {
			out.MonthlyTotalMinor += *m
		} else {
			out.ExcludesForeign = true
		}
	}
	return out, nil
}

func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (Item, error) {
	q := store.New(s.pool)
	cal, err := s.calendarOf(ctx, q, userID)
	if err != nil {
		return Item{}, fmt.Errorf("recurring: get: %w", err)
	}
	r, err := q.GetRecurringItem(ctx, store.GetRecurringItemParams{UserID: userID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return Item{}, ErrNotFound
	}
	if err != nil {
		return Item{}, fmt.Errorf("recurring: get: %w", err)
	}
	return toItem(r, cal), nil
}

// state is the editable part of an item, checked as a whole on create and update.
type state struct {
	kind        string
	name        string
	amount      int64
	cycle       Cycle
	anchor      time.Time
	note        *string
	hasEnvelope bool
}

// validate trims name and note in place and lists every field that is wrong. The anchor is range-checked only
// when it was just given, so an old item stays editable.
func (st *state) validate(today time.Time, checkAnchor bool) error {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }

	st.name = strings.TrimSpace(st.name)
	switch n := utf8.RuneCountInString(st.name); {
	case n == 0:
		bad("name", "REQUIRED")
	case n > maxNameLen:
		bad("name", "TOO_LONG")
	case strings.ContainsRune(st.name, 0):
		bad("name", "INVALID")
	}
	switch st.kind {
	case "EXPENSE", "INCOME":
	case "":
		bad("kind", "REQUIRED")
	default:
		bad("kind", "INVALID")
	}
	if st.amount < 1 || st.amount > ledger.MaxAmountMinor {
		bad("amountMinor", "INVALID")
	}
	switch {
	case st.cycle == "":
		bad("cycle", "REQUIRED")
	case !st.cycle.Valid():
		bad("cycle", "INVALID")
	}
	switch {
	case st.anchor.IsZero():
		bad("anchorDate", "REQUIRED")
	case checkAnchor && st.anchor.Before(today.Add(-maxAnchorAge)):
		bad("anchorDate", "INVALID")
	}
	if st.note != nil {
		n := strings.TrimSpace(*st.note)
		switch {
		case strings.ContainsRune(n, 0):
			bad("note", "INVALID")
		case utf8.RuneCountInString(n) > maxNoteLen:
			bad("note", "TOO_LONG")
		case n == "":
			st.note = nil
		default:
			st.note = &n
		}
	}
	if st.kind == "INCOME" && st.hasEnvelope {
		bad("envelopeId", "NOT_ALLOWED")
	}
	if len(fields) > 0 {
		return &auth.ValidationError{Fields: fields}
	}
	return nil
}

// checkTargets reads the account and Budget an item points at: they must be the user's, active, able to take
// postings, and a tracking account takes no Budget. It returns the account, whose currency the item takes.
func checkTargets(ctx context.Context, q *store.Queries, userID, accountID uuid.UUID, envelopeID *uuid.UUID) (store.Account, error) {
	a, err := q.GetAccount(ctx, store.GetAccountParams{UserID: userID, ID: accountID})
	if errors.Is(err, pgx.ErrNoRows) {
		return a, ledger.ErrNotFound
	}
	if err != nil {
		return a, fmt.Errorf("get account: %w", err)
	}
	if a.IsArchived {
		return a, ledger.ErrArchived
	}
	has, err := q.AccountHasActivePockets(ctx, store.AccountHasActivePocketsParams{UserID: userID, ParentAccountID: &a.ID})
	if err != nil {
		return a, fmt.Errorf("check pockets: %w", err)
	}
	if has {
		return a, ledger.ErrAccountHasPockets
	}
	if envelopeID == nil {
		return a, nil
	}
	if !a.IsBudgeted {
		return a, ledger.ErrEnvelopeNotAllowed
	}
	e, err := q.GetEnvelope(ctx, store.GetEnvelopeParams{UserID: userID, ID: *envelopeID})
	if errors.Is(err, pgx.ErrNoRows) {
		return a, ledger.ErrNotFound
	}
	if err != nil {
		return a, fmt.Errorf("get envelope: %w", err)
	}
	if e.IsArchived {
		return a, ledger.ErrArchived
	}
	return a, nil
}

// Create adds an item whose first due date is its anchor (BR-36). The count runs under the user row lock, so
// two concurrent creates cannot pass the limit together (BR-48).
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Item, error) {
	var out Item
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		cal, err := s.calendarOf(ctx, q, userID)
		if err != nil {
			return err
		}
		out, err = create(ctx, q, userID, cal, in, in.AnchorDate)
		return err
	})
	if err != nil {
		return Item{}, fmt.Errorf("recurring: create: %w", err)
	}
	return out, nil
}

// CheckMonthlyBill lists what is wrong with a setup Bill's name, amount and due day (FR-ONB-07).
func CheckMonthlyBill(name string, amount int64, dueDay int) []auth.FieldError {
	// Any anchor passes: the real one is derived from dueDay.
	st := state{kind: "EXPENSE", name: name, amount: amount, cycle: Monthly, anchor: time.Unix(0, 0)}
	var fields []auth.FieldError
	var ve *auth.ValidationError
	if errors.As(st.validate(time.Time{}, false), &ve) {
		fields = ve.Fields
	}
	if dueDay < 1 || dueDay > 31 {
		fields = append(fields, auth.FieldError{Field: "dueDay", Code: "INVALID"})
	}
	return fields
}

// CreateMonthlyBillTx adds an expense due every dueDay of the month, next on the first such day from today.
func CreateMonthlyBillTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput, dueDay int, now time.Time) (Item, error) {
	cal, err := calendarAt(ctx, q, userID, now)
	if err != nil {
		return Item{}, err
	}
	// The anchor is the latest month that has dueDay, so a short month now does not move the day for good.
	anchor := time.Date(cal.today.Year(), cal.today.Month(), dueDay, 0, 0, 0, 0, time.UTC)
	for back := 1; anchor.Day() != dueDay; back++ {
		anchor = time.Date(cal.today.Year(), cal.today.Month()-time.Month(back), dueDay, 0, 0, 0, 0, time.UTC)
	}
	in.Kind, in.Cycle, in.AnchorDate = "EXPENSE", Monthly, anchor
	return create(ctx, q, userID, cal, in, FirstOnOrAfter(anchor, Monthly, cal.today))
}

// CreateTx is Create in the caller's transaction, with the first due date the first of the cycle from now on.
func CreateTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput, now time.Time) (Item, error) {
	cal, err := calendarAt(ctx, q, userID, now)
	if err != nil {
		return Item{}, err
	}
	return create(ctx, q, userID, cal, in, FirstOnOrAfter(in.AnchorDate, in.Cycle, cal.today))
}

func create(ctx context.Context, q *store.Queries, userID uuid.UUID, cal calendar, in CreateInput, nextDue time.Time) (Item, error) {
	st := state{kind: in.Kind, name: in.Name, amount: in.AmountMinor, cycle: in.Cycle, anchor: in.AnchorDate, note: in.Note, hasEnvelope: in.EnvelopeID != nil}
	if err := st.validate(cal.today, true); err != nil {
		return Item{}, err
	}
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Item{}, fmt.Errorf("lock user: %w", err)
	}
	limit := int64(LimitUser)
	if cal.demo {
		limit = LimitDemo
	}
	n, err := q.CountRecurringItems(ctx, userID)
	if err != nil {
		return Item{}, fmt.Errorf("count items: %w", err)
	}
	if n >= limit {
		return Item{}, ErrLimitReached
	}
	acct, err := checkTargets(ctx, q, userID, in.AccountID, in.EnvelopeID)
	if err != nil {
		return Item{}, err
	}
	if err := category.Check(ctx, q, in.CategoryID, st.kind, "categoryId"); err != nil {
		return Item{}, err
	}
	row, err := q.InsertRecurringItem(ctx, store.InsertRecurringItemParams{
		UserID: userID, Kind: st.kind, Name: st.name, AmountMinor: st.amount, Currency: acct.Currency, AccountID: acct.ID,
		EnvelopeID: in.EnvelopeID, CategoryID: in.CategoryID, Cycle: string(st.cycle), AnchorDate: date(st.anchor),
		NextDueDate: date(nextDue), Note: st.note,
	})
	if err != nil {
		return Item{}, fmt.Errorf("insert item: %w", err)
	}
	return toItem(row, cal), nil
}

// Update edits, pauses or resumes an item. Resuming, or a new anchor or cycle, moves the due date to the first
// occurrence on or after today (BR-37); pausing keeps it.
func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Item, error) {
	var out Item
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		cal, err := s.calendarOf(ctx, q, userID)
		if err != nil {
			return err
		}
		// Only the item row is locked here, no account row, so this cannot cross the settle lock order.
		cur, err := q.LockRecurringItem(ctx, store.LockRecurringItemParams{UserID: userID, ID: id})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		if err != nil {
			return fmt.Errorf("lock item: %w", err)
		}
		arg := store.UpdateRecurringItemParams{
			UserID: userID, ID: id, Name: cur.Name, AmountMinor: cur.AmountMinor, Currency: cur.Currency, AccountID: cur.AccountID,
			EnvelopeID: cur.EnvelopeID, CategoryID: cur.CategoryID, Cycle: cur.Cycle, AnchorDate: cur.AnchorDate,
			NextDueDate: cur.NextDueDate, IsActive: cur.IsActive, Note: cur.Note,
		}
		if in.AccountID != nil {
			arg.AccountID = *in.AccountID
		}
		if in.SetEnvelope {
			arg.EnvelopeID = in.EnvelopeID
		}
		if in.SetCategory {
			arg.CategoryID = in.CategoryID
		}
		if in.SetNote {
			arg.Note = in.Note
		}
		if in.IsActive != nil {
			arg.IsActive = *in.IsActive
		}
		st := state{kind: cur.Kind, name: cur.Name, amount: cur.AmountMinor, cycle: Cycle(cur.Cycle), anchor: cur.AnchorDate.Time, note: arg.Note, hasEnvelope: arg.EnvelopeID != nil}
		if in.Name != nil {
			st.name = *in.Name
		}
		if in.AmountMinor != nil {
			st.amount = *in.AmountMinor
		}
		if in.Cycle != nil {
			st.cycle = *in.Cycle
		}
		if in.AnchorDate != nil {
			st.anchor = *in.AnchorDate
		}
		reanchored := st.anchor != cur.AnchorDate.Time || string(st.cycle) != cur.Cycle
		if err := st.validate(cal.today, st.anchor != cur.AnchorDate.Time); err != nil {
			return err
		}
		if in.AccountID != nil || in.SetEnvelope {
			acct, err := checkTargets(ctx, q, userID, arg.AccountID, arg.EnvelopeID)
			if err != nil {
				return err
			}
			if acct.Currency != cur.Currency {
				return ledger.ErrCurrencyMismatch // the amount would be read in another currency's units
			}
		}
		if in.SetCategory {
			if err := category.Check(ctx, q, in.CategoryID, cur.Kind, "categoryId"); err != nil {
				return err
			}
		}
		arg.Name, arg.AmountMinor, arg.Cycle, arg.AnchorDate, arg.Note = st.name, st.amount, string(st.cycle), date(st.anchor), st.note
		resumed := in.IsActive != nil && *in.IsActive && !cur.IsActive
		if resumed || reanchored {
			arg.NextDueDate = date(FirstOnOrAfter(st.anchor, st.cycle, cal.today))
		}
		row, err := q.UpdateRecurringItem(ctx, arg)
		if err != nil {
			return fmt.Errorf("update item: %w", err)
		}
		out = toItem(row, cal)
		return nil
	})
	if err != nil {
		return Item{}, fmt.Errorf("recurring: update: %w", err)
	}
	return out, nil
}

// Delete removes the item; the journals it settled stay and lose their link.
func (s *Service) Delete(ctx context.Context, userID, id uuid.UUID) error {
	n, err := store.New(s.pool).DeleteRecurringItem(ctx, store.DeleteRecurringItemParams{UserID: userID, ID: id})
	if err != nil {
		return fmt.Errorf("recurring: delete: %w", err)
	}
	if n == 0 {
		return ErrNotFound
	}
	return nil
}

// Settle writes the item's journal and moves its due date one occurrence on, in one transaction (FR-REC-03).
// Lock order: key, demo user, account, item row (ADR-0006); a row that changed since the first read is ErrChanged.
func (s *Service) Settle(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in SettleInput) (ledger.JournalDetail, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (ledger.JournalDetail, error) {
		item, err := q.GetRecurringItem(ctx, store.GetRecurringItemParams{UserID: userID, ID: id})
		if errors.Is(err, pgx.ErrNoRows) {
			return ledger.JournalDetail{}, ErrNotFound
		}
		if err != nil {
			return ledger.JournalDetail{}, fmt.Errorf("get item: %w", err)
		}
		if !item.IsActive {
			return ledger.JournalDetail{}, ErrPaused
		}
		entry := ledger.EntryInput{
			AccountID: item.AccountID, EnvelopeID: item.EnvelopeID, AmountMinor: item.AmountMinor, OccurredAt: in.OccurredAt,
			Note: &item.Name, CategoryID: item.CategoryID, RecurringItemID: &item.ID,
		}
		if in.AmountMinor != nil {
			entry.AmountMinor = *in.AmountMinor
		}
		if entry.OccurredAt.IsZero() {
			entry.OccurredAt = s.clock()
		}
		r, err := s.ledger.EntryTx(ctx, q, userID, item.Kind, entry, func(store.Account) error {
			cur, err := q.LockRecurringItem(ctx, store.LockRecurringItemParams{UserID: userID, ID: id})
			if errors.Is(err, pgx.ErrNoRows) {
				return ErrChanged
			}
			if err != nil {
				return fmt.Errorf("lock item: %w", err)
			}
			if !cur.UpdatedAt.Equal(item.UpdatedAt) {
				return ErrChanged
			}
			return nil
		})
		if err != nil {
			return ledger.JournalDetail{}, err
		}
		next := Advance(item.AnchorDate.Time, Cycle(item.Cycle), item.NextDueDate.Time)
		settledAt := s.clock()
		if _, err := q.AdvanceRecurringItem(ctx, store.AdvanceRecurringItemParams{
			UserID: userID, ID: id, NextDueDate: date(next), LastSettledAt: &settledAt,
		}); err != nil {
			return ledger.JournalDetail{}, fmt.Errorf("advance item: %w", err)
		}
		return ledger.DetailTx(ctx, q, userID, r.Journal.ID)
	})
	if err != nil {
		return ledger.JournalDetail{}, fmt.Errorf("recurring: settle: %w", err)
	}
	return res, nil
}
