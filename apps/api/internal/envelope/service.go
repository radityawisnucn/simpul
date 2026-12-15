// Package envelope manages envelopes (Budget in the UI) and reads their cells.
// It never writes a cell: that is the ledger's job (BR-02).
package envelope

import (
	"context"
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
	// The same ceiling as opening balances (FR-ONB-13).
	maxAmountMinor = 999_999_999_999
)

var colorRe = regexp.MustCompile(`^#[0-9A-Fa-f]{6}$`)

type Envelope struct {
	ID          uuid.UUID
	Name        string
	IsSystem    bool
	Kind        *string // nil on Free Funds
	Icon, Color string
	Period      string
	LimitMinor  *int64
	TargetMinor *int64
	TargetDate  *time.Time
	SortOrder   int32
	IsArchived  bool
	Version     int64
	CreatedAt   time.Time
	Total       account.Money
	Overspent   bool
	Cells       []Cell // detail only
}

type Cell struct {
	AccountID uuid.UUID
	Balance   account.Money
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
}

type Service struct {
	pool *pgxpool.Pool
}

func NewService(pool *pgxpool.Pool) *Service {
	return &Service{pool: pool}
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
		out.Items[i] = toEnvelope(r)
	}
	if out.Total.Currency, err = fill(ctx, q, userID, out.Items, false); err != nil {
		return List{}, fmt.Errorf("envelope: list: %w", err)
	}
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
	out := []Envelope{toEnvelope(row)}
	if _, err := fill(ctx, q, userID, out, true); err != nil {
		return Envelope{}, fmt.Errorf("envelope: get: %w", err)
	}
	return out[0], nil
}

// fill adds totals, and cells when asked, to es and returns the user's base currency.
func fill(ctx context.Context, q *store.Queries, userID uuid.UUID, es []Envelope, withCells bool) (string, error) {
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return "", fmt.Errorf("get user: %w", err)
	}
	cells, err := q.ListCells(ctx, userID)
	if err != nil {
		return "", fmt.Errorf("list cells: %w", err)
	}
	at := make(map[uuid.UUID]int, len(es))
	for i := range es {
		at[es[i].ID] = i
		es[i].Total = account.Money{Currency: user.BaseCurrency}
		if withCells {
			es[i].Cells = []Cell{}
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
			})
		}
	}
	return user.BaseCurrency, nil
}

// Create adds an envelope (FR-ENV-02, BR-41).
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Envelope, error) {
	in, err := ValidateCreate(in)
	if err != nil {
		return Envelope{}, err
	}
	var out Envelope
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		var err error
		out, err = CreateTx(ctx, q, userID, in)
		return err
	})
	if err != nil {
		return Envelope{}, fmt.Errorf("envelope: create: %w", err)
	}
	return out, nil
}

// ValidateCreate checks the input and returns it normalised: defaults filled in, name and icon trimmed.
func ValidateCreate(in CreateInput) (CreateInput, error) {
	state := fields{
		Name: in.Name, Kind: &in.Kind, Icon: DefaultIcon, Color: DefaultColor, Period: in.Period,
		LimitMinor: in.LimitMinor, TargetMinor: in.TargetMinor, TargetDate: in.TargetDate,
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
	return in, nil
}

// CreateTx is Create inside the caller's transaction, which must roll back on any error.
// in must have passed ValidateCreate.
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
	row, err := q.InsertEnvelope(ctx, store.InsertEnvelopeParams{
		UserID: userID, Name: in.Name, Kind: &in.Kind, Icon: *in.Icon, Color: *in.Color,
		BudgetPeriod: in.Period, BudgetLimitMinor: in.LimitMinor,
		TargetMinor: in.TargetMinor, TargetDate: toDate(in.TargetDate),
	})
	if isNameTaken(err) {
		return Envelope{}, ErrNameTaken
	}
	if err != nil {
		return Envelope{}, err
	}
	out := []Envelope{toEnvelope(row)}
	if _, err := fill(ctx, q, userID, out, false); err != nil {
		return Envelope{}, err
	}
	return out[0], nil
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

	if len(errs) > 0 {
		return &auth.ValidationError{Fields: errs}
	}
	return nil
}
