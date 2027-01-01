// Package envelope manages envelopes (Budget in the UI) and reads their cells.
// It never writes a cell: that is the ledger's job (BR-02).
package envelope

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	LimitUser    = 30
	LimitDemo    = 15
	DefaultIcon  = "wallet"
	DefaultColor = "#34C759"

	maxNameLen = 40
	maxIconLen = 40
	maxParts   = 20
	// The same ceiling as opening balances (FR-ONB-13).
	maxAmountMinor = 999_999_999_999
)

var colorRe = regexp.MustCompile(`^#[0-9A-Fa-f]{6}$`)

type Envelope struct {
	ID                uuid.UUID
	Name              string
	IsSystem          bool
	Kind              *string // nil on Free Funds
	Icon, Color       string
	Period            string
	LimitMinor        *int64
	TargetMinor       *int64
	TargetDate        *time.Time
	TargetParts       []GoalPart
	DefaultCategoryID *uuid.UUID // an EXPENSE category (BR-10)
	SortOrder         int32
	IsArchived        bool
	Version           int64
	CreatedAt         time.Time
	Total             account.Money
	Overspent         bool
	Cells             []Cell // detail only

	// Period figures, computed on read (FR-BUD-02).
	Window                 budget.Window // of the limit; the income period without one (BR-23)
	SpentMinor             int64         // expenses in Window (BR-24)
	RemainingMinor         *int64        // nil without a limit (BR-25)
	RequiredPerPeriodMinor *int64        // nil without a target date (BR-29)
}

// GoalPart is one line of a goal's plan (BR-53): a name and an amount, no money of its own.
type GoalPart struct {
	Name        string `json:"name"`
	AmountMinor int64  `json:"amountMinor"`
	Paid        bool   `json:"paid,omitempty"` // covered in full, whatever is saved
}

type Cell struct {
	AccountID uuid.UUID
	Balance   account.Money
	isPocket  bool
}

type List struct {
	Items []Envelope
	Total account.Money
}

type CreateInput struct {
	Name, Kind  string
	Icon, Color *string
	Period      string // empty means NONE
	LimitMinor  *int64
	TargetMinor *int64
	TargetDate  *time.Time
	TargetParts []GoalPart

	DefaultCategoryID *uuid.UUID // an EXPENSE category (BR-10)
}

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock}
}

// List returns Free Funds first, each envelope with the total of its cells (FR-ENV-03).
func (s *Service) List(ctx context.Context, userID uuid.UUID, includeArchived bool) (List, error) {
	q := store.New(s.pool)
	rows, err := q.ListEnvelopes(ctx, store.ListEnvelopesParams{UserID: userID, IncludeArchived: includeArchived})
	if err != nil {
		return List{}, fmt.Errorf("envelope: list: %w", err)
	}
	out := List{Items: make([]Envelope, len(rows))}
	for i, r := range rows {
		if out.Items[i], err = toEnvelope(r); err != nil {
			return List{}, fmt.Errorf("envelope: list: %w", err)
		}
	}
	cal, err := s.fill(ctx, q, userID, out.Items, false)
	if err != nil {
		return List{}, fmt.Errorf("envelope: list: %w", err)
	}
	out.Total.Currency = cal.currency
	for _, e := range out.Items {
		out.Total.AmountMinor += e.Total.AmountMinor
	}
	return out, nil
}

// Get returns one envelope with its cells; archived ones stay readable (FR-ENV-04).
func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (Envelope, error) {
	q := store.New(s.pool)
	row, err := q.GetEnvelope(ctx, store.GetEnvelopeParams{UserID: userID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return Envelope{}, ErrNotFound
	}
	if err != nil {
		return Envelope{}, fmt.Errorf("envelope: get: %w", err)
	}
	e, err := toEnvelope(row)
	if err != nil {
		return Envelope{}, fmt.Errorf("envelope: get: %w", err)
	}
	out := []Envelope{e}
	if _, err := s.fill(ctx, q, userID, out, true); err != nil {
		return Envelope{}, fmt.Errorf("envelope: get: %w", err)
	}
	return out[0], nil
}

// calendar is what the figures need from the user: base currency, pay cycle and today.
type calendar struct {
	currency string
	timezone string
	schedule budget.Schedule
	today    time.Time
}

func (s *Service) calendarOf(ctx context.Context, q *store.Queries, userID uuid.UUID) (calendar, error) {
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return calendar{}, fmt.Errorf("get user: %w", err)
	}
	loc, err := time.LoadLocation(user.Timezone)
	if err != nil {
		return calendar{}, fmt.Errorf("load timezone: %w", err)
	}
	cal := calendar{currency: user.BaseCurrency, timezone: user.Timezone, today: budget.LocalDate(s.clock(), loc)}
	// Both are set once onboarding is done (DAILY has no anchor).
	if user.IncomeFrequency != nil {
		cal.schedule.Frequency = *user.IncomeFrequency
	}
	cal.schedule.Anchor = user.IncomeAnchor.Time
	return cal, nil
}

// fill adds totals, period figures, and cells when asked, to es.
func (s *Service) fill(ctx context.Context, q *store.Queries, userID uuid.UUID, es []Envelope, withCells bool) (calendar, error) {
	cal, err := s.calendarOf(ctx, q, userID)
	if err != nil {
		return calendar{}, err
	}
	cells, err := q.ListCells(ctx, userID)
	if err != nil {
		return calendar{}, fmt.Errorf("list cells: %w", err)
	}
	at := make(map[uuid.UUID]int, len(es))
	ids := make([]uuid.UUID, len(es))
	from, to := cal.today, cal.today // the span of every window
	for i := range es {
		at[es[i].ID], ids[i] = i, es[i].ID
		es[i].Total = account.Money{Currency: cal.currency}
		if withCells {
			es[i].Cells = []Cell{}
		}
		w := cal.schedule.LimitWindow(es[i].Period, cal.today)
		es[i].Window = w
		if w.Start.Before(from) {
			from = w.Start
		}
		if w.End.After(to) {
			to = w.End
		}
	}
	for _, c := range cells {
		i, ok := at[c.EnvelopeID]
		if !ok {
			continue
		}
		es[i].Total.AmountMinor += c.BalanceMinor
		es[i].Overspent = es[i].Overspent || c.BalanceMinor < 0
		if withCells {
			es[i].Cells = append(es[i].Cells, Cell{
				AccountID: c.AccountID,
				Balance:   account.Money{AmountMinor: c.BalanceMinor, Currency: c.Currency},
				isPocket:  c.ParentAccountID != nil,
			})
		}
	}
	days, err := q.ListDailySpent(ctx, store.ListDailySpentParams{
		Timezone: cal.timezone, UserID: userID, EnvelopeIds: ids, FromDate: toDate(&from), ToDate: toDate(&to),
	})
	if err != nil {
		return calendar{}, fmt.Errorf("list spent: %w", err)
	}
	for _, d := range days {
		if i, ok := at[d.EnvelopeID]; ok && es[i].Window.Contains(d.Day.Time) {
			es[i].SpentMinor += d.SpentMinor
		}
	}
	for i := range es {
		e := &es[i]
		if e.LimitMinor != nil {
			remaining := *e.LimitMinor - e.SpentMinor
			e.RemainingMinor = &remaining
		}
	}
	if err := fillRequired(ctx, q, userID, es, cal); err != nil {
		return calendar{}, err
	}
	return cal, nil
}

// fillRequired sets BR-29 on active Budgets with a target date. It counts from the total at the start
// of the income period, so es must already hold the current totals.
func fillRequired(ctx context.Context, q *store.Queries, userID uuid.UUID, es []Envelope, cal calendar) error {
	start := map[uuid.UUID]int64{}
	var ids []uuid.UUID
	for _, e := range es {
		if e.TargetMinor != nil && e.TargetDate != nil && !e.IsArchived {
			start[e.ID] = e.Total.AmountMinor
			ids = append(ids, e.ID)
		}
	}
	if len(ids) == 0 {
		return nil
	}
	from := cal.schedule.Period(cal.today).Start
	net, err := q.ListNetSince(ctx, store.ListNetSinceParams{
		UserID: userID, EnvelopeIds: ids, FromDate: toDate(&from), Timezone: cal.timezone,
	})
	if err != nil {
		return fmt.Errorf("list net since period start: %w", err)
	}
	for _, n := range net {
		start[n.EnvelopeID] -= n.NetMinor
	}
	for i := range es {
		e := &es[i]
		if total, ok := start[e.ID]; ok {
			paid := paidMinor(e.TargetParts)
			// Money of this period that paid for a part was in the start total too (BR-29).
			total -= min(max(e.SpentMinor, 0), paid)
			required := cal.schedule.RequiredPerPeriod(total, *e.TargetMinor-paid, *e.TargetDate, cal.today)
			e.RequiredPerPeriodMinor = &required
		}
	}
	return nil
}

// Create adds an envelope (FR-ENV-02, BR-41).
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Envelope, error) {
	in, err := ValidateCreate(in)
	if err != nil {
		return Envelope{}, err
	}
	var out []Envelope
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		if err := category.Check(ctx, q, in.DefaultCategoryID, "EXPENSE", "defaultCategoryId"); err != nil {
			return err
		}
		e, err := CreateTx(ctx, q, userID, in)
		if err != nil {
			return err
		}
		out = []Envelope{e}
		_, err = s.fill(ctx, q, userID, out, false)
		return err
	})
	if err != nil {
		return Envelope{}, fmt.Errorf("envelope: create: %w", err)
	}
	return out[0], nil
}

// ValidateCreate checks the input and returns it normalised: defaults filled in, name and icon trimmed.
func ValidateCreate(in CreateInput) (CreateInput, error) {
	state := fields{
		Name: in.Name, Kind: &in.Kind, Icon: DefaultIcon, Color: DefaultColor, Period: in.Period,
		LimitMinor: in.LimitMinor, TargetMinor: in.TargetMinor, TargetDate: in.TargetDate,
		TargetParts: in.TargetParts,
	}
	if in.Icon != nil {
		state.Icon = *in.Icon
	}
	if in.Color != nil {
		state.Color = *in.Color
	}
	if state.Period == "" {
		state.Period = "NONE"
	}
	if err := state.validate(); err != nil {
		return in, err
	}
	in.Name, in.Icon, in.Color, in.Period = state.Name, &state.Icon, &state.Color, state.Period
	in.TargetParts = state.TargetParts
	return in, nil
}

// CreateTx is Create inside the caller's transaction, which must roll back on any error.
// in must have passed ValidateCreate. Totals and period figures are left empty.
func CreateTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput) (Envelope, error) {
	// The user row lock serialises the limit check across concurrent creates (as for accounts).
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Envelope{}, fmt.Errorf("lock user: %w", err)
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return Envelope{}, fmt.Errorf("get user: %w", err)
	}
	limit := int64(LimitUser)
	if user.IsDemo {
		limit = LimitDemo
	}
	n, err := q.CountActiveEnvelopes(ctx, userID)
	if err != nil {
		return Envelope{}, fmt.Errorf("count envelopes: %w", err)
	}
	if n >= limit {
		return Envelope{}, ErrLimitReached
	}
	parts, err := encodeParts(in.TargetParts)
	if err != nil {
		return Envelope{}, err
	}
	row, err := q.InsertEnvelope(ctx, store.InsertEnvelopeParams{
		UserID: userID, Name: in.Name, Kind: &in.Kind, Icon: *in.Icon, Color: *in.Color,
		BudgetPeriod: in.Period, BudgetLimitMinor: in.LimitMinor,
		TargetMinor: in.TargetMinor, TargetDate: toDate(in.TargetDate), DefaultCategoryID: in.DefaultCategoryID,
		TargetParts: parts,
	})
	if isNameTaken(err) {
		return Envelope{}, ErrNameTaken
	}
	if err != nil {
		return Envelope{}, err
	}
	return toEnvelope(row)
}

// fields is the editable state of an envelope, checked as a whole on create and update.
type fields struct {
	Name        string
	Kind        *string // nil on Free Funds
	Icon, Color string
	Period      string
	LimitMinor  *int64
	TargetMinor *int64
	TargetDate  *time.Time
	TargetParts []GoalPart
}

// validate trims the name and icon and rejects a state the schema would not take.
func (f *fields) validate() error {
	var errs []auth.FieldError
	bad := func(field, code string) { errs = append(errs, auth.FieldError{Field: field, Code: code}) }

	f.Name = strings.TrimSpace(f.Name)
	switch n := utf8.RuneCountInString(f.Name); {
	case n == 0:
		bad("name", "REQUIRED")
	case n > maxNameLen:
		bad("name", "TOO_LONG")
	}
	if f.Kind != nil {
		switch *f.Kind {
		case "":
			bad("kind", "REQUIRED")
		case "NEEDS", "WANTS", "SAVINGS":
		default:
			bad("kind", "INVALID")
		}
	}
	f.Icon = strings.TrimSpace(f.Icon)
	if n := utf8.RuneCountInString(f.Icon); n == 0 || n > maxIconLen {
		bad("icon", "INVALID")
	}
	if !colorRe.MatchString(f.Color) {
		bad("color", "INVALID")
	}

	amount := func(field string, v int64) {
		if v <= 0 || v > maxAmountMinor {
			bad(field, "INVALID")
		}
	}
	switch f.Period {
	case "NONE":
		if f.LimitMinor != nil {
			bad("budgetLimitMinor", "NOT_ALLOWED")
		}
	case "DAILY", "WEEKLY", "MONTHLY":
		if f.LimitMinor == nil {
			bad("budgetLimitMinor", "REQUIRED")
		} else {
			amount("budgetLimitMinor", *f.LimitMinor)
		}
	default:
		bad("budgetPeriod", "INVALID")
	}
	if f.TargetMinor != nil {
		if f.Kind == nil || *f.Kind != "SAVINGS" {
			bad("targetMinor", "NOT_ALLOWED")
		} else {
			amount("targetMinor", *f.TargetMinor)
		}
	}
	if f.TargetDate != nil && f.TargetMinor == nil {
		bad("targetDate", "NOT_ALLOWED")
	}
	f.validateParts(bad)

	if len(errs) > 0 {
		return &auth.ValidationError{Fields: errs}
	}
	return nil
}

// validateParts checks the plan of a goal (BR-53) and trims its names.
func (f *fields) validateParts(bad func(field, code string)) {
	if len(f.TargetParts) == 0 {
		return
	}
	if f.TargetMinor == nil {
		bad("targetParts", "NOT_ALLOWED")
		return
	}
	if len(f.TargetParts) > maxParts {
		bad("targetParts", "TOO_LONG")
		return
	}
	parts := make([]GoalPart, len(f.TargetParts))
	var total int64
	for i, p := range f.TargetParts {
		at := fmt.Sprintf("targetParts[%d]", i)
		p.Name = strings.TrimSpace(p.Name)
		switch n := utf8.RuneCountInString(p.Name); {
		case n == 0:
			bad(at+".name", "REQUIRED")
		case n > maxNameLen:
			bad(at+".name", "TOO_LONG")
		}
		if p.AmountMinor <= 0 || p.AmountMinor > maxAmountMinor {
			bad(at+".amountMinor", "INVALID")
		} else {
			total += p.AmountMinor // at most 20 capped amounts: no overflow
		}
		parts[i] = p
	}
	if total > *f.TargetMinor {
		bad("targetParts", "INVALID")
	}
	f.TargetParts = parts
}

func paidMinor(parts []GoalPart) int64 {
	var sum int64
	for _, p := range parts {
		if p.Paid {
			sum += p.AmountMinor
		}
	}
	return sum
}

func encodeParts(parts []GoalPart) ([]byte, error) {
	if len(parts) == 0 {
		return []byte("[]"), nil
	}
	b, err := json.Marshal(parts)
	if err != nil {
		return nil, fmt.Errorf("encode goal parts: %w", err)
	}
	return b, nil
}
