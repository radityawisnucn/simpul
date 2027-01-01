package wealth

import (
	"context"
	"errors"
	"fmt"
	"sort"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/market"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// LimitUser and LimitDemo are BR-41: active assets per user.
	LimitUser = 100
	LimitDemo = 50

	maxNameLen   = 60
	maxSymbolLen = 20
	maxNoteLen   = 140
)

var (
	ErrNotFound        = errors.New("asset not found")
	ErrLimitReached    = errors.New("asset limit reached")
	ErrVersionConflict = errors.New("asset version conflict")
	ErrArchived        = errors.New("asset archived")
)

// classes is the display order of groups; DEBT comes last.
var classes = []string{"STOCK", "CRYPTO", "MUTUAL_FUND", "GOLD", "DEPOSIT", "DEBT"}

func classRank(c string) int {
	for i, k := range classes {
		if k == c {
			return i
		}
	}
	return len(classes)
}

// Money is an amount in minor units of one currency.
type Money struct {
	AmountMinor int64
	Currency    string
}

// Asset is one holding or debt. Quantity and prices are canonical decimal strings; Value, Cost and PnL are in the
// quote currency (BR-30). Cost, PnL and PnLPct are nil without an average buy price.
type Asset struct {
	ID                        uuid.UUID
	Class, Name               string
	Symbol                    *string
	Quantity, CurrentPrice    string
	AvgBuyPrice               *string
	QuoteCurrency             string
	MaturityDate              *time.Time
	InterestRatePct, Note     *string
	PriceUpdatedAt, CreatedAt time.Time
	IsArchived                bool
	Version                   int64
	Value                     Money
	Cost, PnL                 *Money
	PnLPct                    *string
	// FollowsMarket is a price the job keeps up to date (ADR-0073).
	FollowsMarket bool
}

// Group is the assets of one class.
type Group struct {
	Class  string
	Assets []Asset
}

type CreateInput struct {
	Class, Name                 string
	Symbol                      *string
	Quantity                    string // empty means 1 for DEPOSIT and DEBT
	AvgBuyPrice                 *string
	CurrentPrice, QuoteCurrency string
	MaturityDate                *time.Time
	InterestRatePct, Note       *string
	FollowsMarket               bool
}

// UpdateInput is a patch: nil keeps a field. An empty string clears Symbol, AvgBuyPrice, InterestRatePct and Note;
// a maturity date cannot be cleared (D-80). Class and quote currency never change.
type UpdateInput struct {
	Version                   int64
	Name, Symbol, Quantity    *string
	AvgBuyPrice, CurrentPrice *string
	MaturityDate              *time.Time
	InterestRatePct, Note     *string
	FollowsMarket             *bool
}

type ListInput struct {
	IncludeArchived bool
	Class           *string
}

// AccountLister is what the summary needs from the account package.
type AccountLister interface {
	List(ctx context.Context, userID uuid.UUID, includeArchived bool) (account.List, error)
}

type Service struct {
	pool     *pgxpool.Pool
	accounts AccountLister
	clock    func() time.Time
}

func NewService(pool *pgxpool.Pool, accounts AccountLister, clock func() time.Time) *Service {
	return &Service{pool: pool, accounts: accounts, clock: clock}
}

// fields is an asset's editable state, before or after a patch.
type fields struct {
	class, quote, name, quantity, price string
	symbol, avg, rate, note             *string
	maturity                            *time.Time
	follows                             bool
}

// calc is what a valid fields value works out to.
type calc struct {
	f           fields
	value, cost int64
	hasCost     bool
}

// check validates f and lists every problem at once. Strings in the result are canonical.
func (f fields) check() (calc, error) {
	var errs []auth.FieldError
	bad := func(field, code string) { errs = append(errs, auth.FieldError{Field: field, Code: code}) }

	switch {
	case f.class == "":
		bad("assetClass", "REQUIRED")
	case classRank(f.class) == len(classes):
		bad("assetClass", "INVALID")
	}
	f.name = strings.TrimSpace(f.name)
	switch n := utf8.RuneCountInString(f.name); {
	case n == 0:
		bad("name", "REQUIRED")
	case n > maxNameLen:
		bad("name", "TOO_LONG")
	}
	f.symbol = checkText(f.symbol, maxSymbolLen, "symbol", bad)
	f.note = checkText(f.note, maxNoteLen, "note", bad)
	switch f.quote {
	case "":
		bad("quoteCurrency", "REQUIRED")
	case "IDR", "USD":
	default:
		bad("quoteCurrency", "INVALID")
	}

	if f.follows {
		if f.symbol != nil {
			up := strings.ToUpper(*f.symbol)
			f.symbol = &up
		}
		if f.symbol == nil || !market.Known(f.class, *f.symbol) {
			bad("followsMarket", "NOT_ALLOWED")
		}
	}

	debtLike := f.class == "DEPOSIT" || f.class == "DEBT"
	if f.quantity == "" && debtLike {
		f.quantity = "1"
	}
	qty, qerr := ParseQuantity(f.quantity)
	switch {
	case f.quantity == "":
		bad("quantity", "REQUIRED")
	case qerr != nil, qty.IsZero(), debtLike && !qty.IsOne():
		bad("quantity", "INVALID")
	default:
		f.quantity = qty.String()
	}
	price, perr := ParsePrice(f.price)
	switch {
	case f.price == "":
		bad("currentPrice", "REQUIRED")
	case perr != nil:
		bad("currentPrice", "INVALID")
	default:
		f.price = price.String()
	}

	var out calc
	var avg Decimal
	if f.avg != nil {
		var err error
		if avg, err = ParsePrice(*f.avg); err != nil {
			bad("avgBuyPrice", "INVALID")
		} else {
			s := avg.String()
			f.avg, out.hasCost = &s, true
		}
	}
	if f.rate != nil {
		if r, err := ParseRate(*f.rate); err != nil {
			bad("interestRatePct", "INVALID")
		} else {
			s := r.String()
			f.rate = &s
		}
	}
	if !debtLike && f.class != "" && classRank(f.class) < len(classes) {
		if f.maturity != nil {
			bad("maturityDate", "NOT_ALLOWED")
		}
		if f.rate != nil {
			bad("interestRatePct", "NOT_ALLOWED")
		}
	}
	if f.maturity != nil {
		d := f.maturity.UTC().Truncate(24 * time.Hour)
		f.maturity = &d
	}

	// Value and cost must stay inside the ledger ceiling, or the summary could overflow.
	if qerr == nil && perr == nil && f.quote != "" && (f.quote == "IDR" || f.quote == "USD") {
		var err error
		if out.value, err = Value(qty, price, f.quote); err != nil {
			bad("currentPrice", "INVALID")
		}
		if out.hasCost {
			if out.cost, err = Value(qty, avg, f.quote); err != nil {
				bad("avgBuyPrice", "INVALID")
			}
		}
	}
	if len(errs) > 0 {
		return calc{}, &auth.ValidationError{Fields: errs}
	}
	out.f = f
	return out, nil
}

// checkText trims an optional text; an empty one counts as absent.
func checkText(s *string, max int, field string, bad func(field, code string)) *string {
	if s == nil {
		return nil
	}
	t := strings.TrimSpace(*s)
	if t == "" {
		return nil
	}
	if utf8.RuneCountInString(t) > max {
		bad(field, "TOO_LONG")
	}
	return &t
}

func pgDate(t *time.Time) pgtype.Date {
	if t == nil {
		return pgtype.Date{}
	}
	return pgtype.Date{Time: *t, Valid: true}
}

// Create adds an asset (FR-WLT-01). The user row lock serialises the BR-41 limit check across concurrent creates.
func (s *Service) Create(ctx context.Context, userID uuid.UUID, in CreateInput) (Asset, error) {
	var out Asset
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		var err error
		out, err = CreateTx(ctx, q, userID, in)
		return err
	})
	if err != nil {
		var ve *auth.ValidationError
		if errors.As(err, &ve) {
			return Asset{}, err
		}
		return Asset{}, fmt.Errorf("wealth: create: %w", err)
	}
	return out, nil
}

// CreateTx is Create inside the caller's transaction, e.g. the demo's sample data.
func CreateTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in CreateInput) (Asset, error) {
	c, err := fields{
		class: in.Class, quote: in.QuoteCurrency, name: in.Name, quantity: in.Quantity, price: in.CurrentPrice,
		symbol: in.Symbol, avg: in.AvgBuyPrice, rate: in.InterestRatePct, note: in.Note, maturity: in.MaturityDate,
		follows: in.FollowsMarket,
	}.check()
	if err != nil {
		return Asset{}, err
	}
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Asset{}, fmt.Errorf("lock user: %w", err)
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return Asset{}, fmt.Errorf("get user: %w", err)
	}
	limit := int64(LimitUser)
	if user.IsDemo {
		limit = LimitDemo
	}
	n, err := q.CountActiveAssets(ctx, userID)
	if err != nil {
		return Asset{}, fmt.Errorf("count: %w", err)
	}
	if n >= limit {
		return Asset{}, ErrLimitReached
	}
	f := c.f
	row, err := q.InsertAsset(ctx, store.InsertAssetParams{
		UserID: userID, AssetClass: f.class, Name: f.name, Symbol: f.symbol, Quantity: f.quantity,
		AvgBuyPrice: f.avg, CurrentPrice: f.price, QuoteCurrency: f.quote, MaturityDate: pgDate(f.maturity),
		InterestRatePct: f.rate, Note: f.note, FollowsMarket: f.follows,
	})
	if err != nil {
		return Asset{}, err
	}
	return toAsset(store.ListAssetsRow(row))
}

// Update patches an asset under optimistic locking (spec 9.3). The patch is merged over the locked row and the
// whole result is validated again, so a rule that depends on the class holds for a partial update too.
func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Asset, error) {
	var out Asset
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		cur, err := q.LockAsset(ctx, store.LockAssetParams{ID: id, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		if err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		switch {
		case cur.IsArchived:
			return ErrArchived
		case cur.Version != in.Version:
			return ErrVersionConflict
		}
		f := rowFields(cur)
		set := func(dst **string, v *string) {
			if v != nil {
				*dst = nilIfEmpty(*v)
			}
		}
		if in.Name != nil {
			f.name = *in.Name
		}
		if in.Quantity != nil {
			f.quantity = *in.Quantity
		}
		if in.CurrentPrice != nil {
			f.price = *in.CurrentPrice
		}
		set(&f.symbol, in.Symbol)
		set(&f.avg, in.AvgBuyPrice)
		set(&f.rate, in.InterestRatePct)
		set(&f.note, in.Note)
		if in.MaturityDate != nil {
			f.maturity = in.MaturityDate
		}
		if in.FollowsMarket != nil {
			f.follows = *in.FollowsMarket
		}
		c, err := f.check()
		if err != nil {
			return err
		}
		f = c.f
		before, err := toAsset(store.ListAssetsRow(cur))
		if err != nil {
			return err
		}
		priceAt := cur.PriceUpdatedAt
		if f.price != before.CurrentPrice {
			priceAt = s.clock()
		}
		if f.follows != cur.FollowsMarket {
			if err := q.SetAssetFollowsMarket(ctx, store.SetAssetFollowsMarketParams{ID: id, UserID: userID, FollowsMarket: f.follows, Symbol: f.symbol}); err != nil {
				return fmt.Errorf("follow the market: %w", err)
			}
		}
		row, err := q.UpdateAsset(ctx, store.UpdateAssetParams{
			ID: id, UserID: userID, Version: in.Version, Name: f.name, Symbol: f.symbol, Quantity: f.quantity,
			AvgBuyPrice: f.avg, CurrentPrice: f.price, MaturityDate: pgDate(f.maturity), InterestRatePct: f.rate,
			Note: f.note, PriceUpdatedAt: priceAt,
		})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrVersionConflict
		}
		if err != nil {
			return err
		}
		out, err = toAsset(store.ListAssetsRow(row))
		return err
	})
	if err != nil {
		return Asset{}, fmt.Errorf("wealth: update: %w", err)
	}
	return out, nil
}

// Archive hides an asset from lists and totals; it frees a slot under the BR-41 limit.
func (s *Service) Archive(ctx context.Context, userID, id uuid.UUID) error {
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		cur, err := q.LockAsset(ctx, store.LockAssetParams{ID: id, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		if err != nil {
			return fmt.Errorf("lock: %w", err)
		}
		if cur.IsArchived {
			return ErrArchived
		}
		return q.ArchiveAsset(ctx, store.ArchiveAssetParams{ID: id, UserID: userID})
	})
	if err != nil {
		return fmt.Errorf("wealth: archive: %w", err)
	}
	return nil
}

// List returns the user's assets grouped by class (FR-WLT-04), classes in a fixed order and assets oldest first.
func (s *Service) List(ctx context.Context, userID uuid.UUID, in ListInput) ([]Group, error) {
	if in.Class != nil && classRank(*in.Class) == len(classes) {
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "assetClass", Code: "INVALID"}}}
	}
	rows, err := store.New(s.pool).ListAssets(ctx, store.ListAssetsParams{UserID: userID, IncludeArchived: in.IncludeArchived, AssetClass: in.Class})
	if err != nil {
		return nil, fmt.Errorf("wealth: list: %w", err)
	}
	return groupRows(rows)
}

func groupRows(rows []store.ListAssetsRow) ([]Group, error) {
	groups := []Group{}
	idx := map[string]int{}
	for _, r := range rows {
		a, err := toAsset(r)
		if err != nil {
			return nil, err
		}
		i, ok := idx[a.Class]
		if !ok {
			i = len(groups)
			idx[a.Class] = i
			groups = append(groups, Group{Class: a.Class})
		}
		groups[i].Assets = append(groups[i].Assets, a)
	}
	sort.SliceStable(groups, func(i, j int) bool { return classRank(groups[i].Class) < classRank(groups[j].Class) })
	return groups, nil
}

func nilIfEmpty(s string) *string {
	if s == "" {
		return nil
	}
	return &s
}

func rowFields(r store.LockAssetRow) fields {
	f := fields{
		class: r.AssetClass, quote: r.QuoteCurrency, name: r.Name, quantity: r.Quantity, price: r.CurrentPrice,
		symbol: r.Symbol, avg: nilIfEmpty(r.AvgBuyPrice), rate: nilIfEmpty(r.InterestRatePct), note: r.Note, follows: r.FollowsMarket,
	}
	if r.MaturityDate.Valid {
		d := r.MaturityDate.Time
		f.maturity = &d
	}
	return f
}

// toAsset turns a stored row into an Asset with its BR-30 figures.
func toAsset(r store.ListAssetsRow) (Asset, error) {
	stored := rowFields(store.LockAssetRow(r))
	stored.follows = false // a coin the app stopped following keeps its last price
	c, err := stored.check()
	if err != nil {
		return Asset{}, fmt.Errorf("stored asset %s is invalid: %w", r.ID, err)
	}
	f := c.f
	a := Asset{
		ID: r.ID, Class: f.class, Name: f.name, Symbol: f.symbol, Quantity: f.quantity, CurrentPrice: f.price,
		AvgBuyPrice: f.avg, QuoteCurrency: f.quote, MaturityDate: f.maturity, InterestRatePct: f.rate, Note: f.note,
		PriceUpdatedAt: r.PriceUpdatedAt, CreatedAt: r.CreatedAt, IsArchived: r.IsArchived, Version: r.Version,
		Value: Money{AmountMinor: c.value, Currency: f.quote}, FollowsMarket: r.FollowsMarket,
	}
	if c.hasCost {
		pnl, pct := PnL(c.value, c.cost)
		a.Cost = &Money{AmountMinor: c.cost, Currency: f.quote}
		a.PnL = &Money{AmountMinor: pnl, Currency: f.quote}
		a.PnLPct = nilIfEmpty(pct)
	}
	return a, nil
}
