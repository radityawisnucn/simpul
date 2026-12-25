package account

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	LimitUser    = 40
	LimitDemo    = 20
	DefaultColor = "#1F6FEB"

	maxNameLen            = 40
	maxInstitutionNameLen = 60
	maxInstitutionCodeLen = 40
	maxCardDesignLen      = 60
)

var cardDesignRe = regexp.MustCompile(`^[a-z0-9]+(-[a-z0-9]+)*$`)

var colorRe = regexp.MustCompile(`^#[0-9A-Fa-f]{6}$`)

type Money struct {
	AmountMinor int64
	Currency    string
}

type Account struct {
	ID              uuid.UUID
	ParentID        *uuid.UUID
	Name, Type      string
	InstitutionCode *string
	InstitutionName string
	Currency        string
	IsBudgeted      bool
	Balance         Money
	Color           string
	CardDesign      *string // nil shows the institution's default art (ADR-0029)
	SortOrder       int32
	IsArchived      bool
	Version         int64
	CreatedAt       time.Time
	Pockets         []Account
	Cells           []Cell // detail only
}

// Cell is the money of one envelope in this account.
type Cell struct {
	EnvelopeID uuid.UUID
	Balance    Money
}

type CreateInput struct {
	Name            string
	ParentID        *uuid.UUID
	Type            string
	InstitutionCode *string
	InstitutionName string
	Currency        string
	IsBudgeted      *bool
	Color           *string
	CardDesign      *string // Wallets only; nil shows the default art
	// OpeningBalanceMinor above zero posts an OPENING_BALANCE journal on the new account.
	OpeningBalanceMinor int64
	// Key makes the create safe to retry; the zero Key means no idempotency (internal callers).
	Key idempotency.Key
}

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool) *Service {
	return &Service{pool: pool, clock: time.Now}
}

// WithClock replaces the clock that decides whether a rate is stale (tests).
func (s *Service) WithClock(clock func() time.Time) *Service {
	s.clock = clock
	return s
}

func toAccount(row store.Account) Account {
	return Account{
		ID: row.ID, ParentID: row.ParentAccountID, Name: row.Name, Type: row.Type,
		InstitutionCode: row.InstitutionCode, InstitutionName: row.InstitutionName,
		Currency: row.Currency, IsBudgeted: row.IsBudgeted,
		Balance: Money{AmountMinor: row.BalanceMinor, Currency: row.Currency},
		Color:   row.Color, CardDesign: row.CardDesign, SortOrder: row.SortOrder, IsArchived: row.IsArchived,
		Version: row.Version, CreatedAt: row.CreatedAt,
	}
}

// Create adds a Wallet, or a Pocket when in.ParentID is set (BR-11, BR-41, BR-48). A new Pocket of a
// funded Wallet (one with no active Pockets) takes over the Wallet's money in one journal (ADR-0020); an
// opening balance is a journal on the new account. Both run in this transaction, so a failed journal
// leaves no account.
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Account, error) {
	out, err := idempotency.Run(ctx, s.pool, userID, in.Key, func(q *store.Queries) (Account, error) {
		// Validated inside Run, so a stored key answers first (replay or 422).
		in, err := ValidateCreate(in)
		if err != nil {
			return Account{}, err
		}
		return CreateTx(ctx, q, userID, in)
	})
	if err != nil {
		return Account{}, fmt.Errorf("account: create: %w", err)
	}
	return out, nil
}

// CreateTx is Create inside the caller's transaction, which must roll back on any error.
// in must have passed ValidateCreate.
func CreateTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput) (Account, error) {
	a, err := create(ctx, q, userID, in)
	if isNameTaken(err) {
		return Account{}, ErrNameTaken
	}
	return a, err
}

func create(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput) (Account, error) {
	// The user row lock serialises the limit check across concurrent creates.
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Account{}, fmt.Errorf("lock user: %w", err)
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return Account{}, fmt.Errorf("get user: %w", err)
	}
	params := store.InsertAccountParams{UserID: userID, Name: in.Name}
	var parent store.Account
	if in.ParentID != nil {
		parent, err = lockParent(ctx, q, userID, *in.ParentID)
		if err != nil {
			return Account{}, err
		}
		params.ParentAccountID = in.ParentID
		params.Type = parent.Type
		params.InstitutionCode = parent.InstitutionCode
		params.InstitutionName = parent.InstitutionName
		params.Currency = parent.Currency
		params.IsBudgeted = parent.IsBudgeted
		params.Color = parent.Color
	} else {
		if *in.IsBudgeted && in.Currency != user.BaseCurrency {
			return Account{}, ErrCurrencyMismatch
		}
		params.Type = in.Type
		params.InstitutionCode = in.InstitutionCode
		params.InstitutionName = in.InstitutionName
		params.Currency = in.Currency
		params.IsBudgeted = *in.IsBudgeted
		params.Color = DefaultColor
		params.CardDesign = in.CardDesign
	}
	if in.Color != nil {
		params.Color = *in.Color
	}

	// Counted after the parent lookup, so another user's parent id answers 404, not 409.
	limit := int64(LimitUser)
	if user.IsDemo {
		limit = LimitDemo
	}
	n, err := q.CountActiveAccounts(ctx, userID)
	if err != nil {
		return Account{}, fmt.Errorf("count accounts: %w", err)
	}
	if n >= limit {
		return Account{}, ErrLimitReached
	}

	row, err := q.InsertAccount(ctx, params)
	if err != nil {
		return Account{}, err
	}
	at := time.Now()
	if in.ParentID != nil {
		if row.BalanceMinor, err = ledger.MoveToPocket(ctx, q, userID, user.IsDemo, parent, row, at); err != nil {
			return Account{}, err
		}
	}
	if in.OpeningBalanceMinor > 0 {
		if row.BalanceMinor, err = ledger.OpenBalance(ctx, q, userID, user.IsDemo, row, in.OpeningBalanceMinor, at); err != nil {
			return Account{}, err
		}
	}
	return toAccount(row), nil
}

// lockParent locks the Wallet and its Pockets in id order and checks it can take a new Pocket.
// What the Wallet holds is not checked here: create moves it into the new Pocket.
func lockParent(ctx context.Context, q *store.Queries, userID, parentID uuid.UUID) (store.Account, error) {
	rows, err := q.LockAccountTree(ctx, store.LockAccountTreeParams{UserID: userID, ID: parentID})
	if err != nil {
		return store.Account{}, fmt.Errorf("lock parent: %w", err)
	}
	for _, r := range rows {
		if r.ID != parentID {
			continue
		}
		switch {
		case r.ParentAccountID != nil:
			return store.Account{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "parentAccountId", Code: "NOT_A_WALLET"}}}
		case r.IsArchived:
			return store.Account{}, ErrArchived
		}
		return r, nil
	}
	return store.Account{}, ErrNotFound
}

// ValidateCreate checks everything that needs no database and returns the normalised input.
// Only ParentID being set matters here, so a caller may pass a placeholder id for a Pocket.
func ValidateCreate(in CreateInput) (CreateInput, error) {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }

	in.Name = checkName(in.Name, bad)
	checkColor(in.Color, bad)
	if in.OpeningBalanceMinor < 0 || in.OpeningBalanceMinor > ledger.MaxAmountMinor {
		bad("openingBalanceMinor", "INVALID")
	}

	if in.ParentID != nil {
		if in.Type != "" {
			bad("type", "NOT_ALLOWED")
		}
		if in.InstitutionCode != nil {
			bad("institutionCode", "NOT_ALLOWED")
		}
		if in.InstitutionName != "" {
			bad("institutionName", "NOT_ALLOWED")
		}
		if in.Currency != "" {
			bad("currency", "NOT_ALLOWED")
		}
		if in.IsBudgeted != nil {
			bad("isBudgeted", "NOT_ALLOWED")
		}
		if in.CardDesign != nil {
			bad("cardDesign", "NOT_ALLOWED")
		}
	} else {
		switch in.Type {
		case "":
			bad("type", "REQUIRED")
		case "BANK", "EWALLET", "CASH":
		default:
			bad("type", "INVALID")
		}
		in.InstitutionName = checkInstitutionName(in.InstitutionName, bad)
		in.InstitutionCode = checkInstitutionCode(in.InstitutionCode, bad)
		switch in.Currency {
		case "":
			bad("currency", "REQUIRED")
		case "IDR", "USD":
		default:
			bad("currency", "INVALID")
		}
		if in.IsBudgeted == nil {
			bad("isBudgeted", "REQUIRED")
		}
		if in.CardDesign != nil {
			checkCardDesign(*in.CardDesign, bad)
		}
	}

	if len(fields) > 0 {
		return in, &auth.ValidationError{Fields: fields}
	}
	return in, nil
}

func isNameTaken(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505" &&
		(pgErr.ConstraintName == "ux_accounts_user_name" || pgErr.ConstraintName == "ux_accounts_pocket_name")
}

// The check helpers record field errors through bad and return the trimmed value.
func checkName(name string, bad func(field, code string)) string {
	name = strings.TrimSpace(name)
	switch n := utf8.RuneCountInString(name); {
	case n == 0:
		bad("name", "REQUIRED")
	case n > maxNameLen:
		bad("name", "TOO_LONG")
	}
	return name
}

func checkColor(color *string, bad func(field, code string)) {
	if color != nil && !colorRe.MatchString(*color) {
		bad("color", "INVALID")
	}
}

func checkInstitutionName(name string, bad func(field, code string)) string {
	name = strings.TrimSpace(name)
	switch n := utf8.RuneCountInString(name); {
	case n == 0:
		bad("institutionName", "REQUIRED")
	case n > maxInstitutionNameLen:
		bad("institutionName", "TOO_LONG")
	}
	return name
}

func checkInstitutionCode(code *string, bad func(field, code string)) *string {
	if code == nil {
		return nil
	}
	trimmed := strings.TrimSpace(*code)
	switch n := utf8.RuneCountInString(trimmed); {
	case n == 0:
		bad("institutionCode", "INVALID")
	case n > maxInstitutionCodeLen:
		bad("institutionCode", "TOO_LONG")
	case !catalog.Known(trimmed):
		bad("institutionCode", "UNKNOWN")
	}
	return &trimmed
}
