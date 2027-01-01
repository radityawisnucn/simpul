// Package onboarding finishes a user's setup in one transaction (FR-ONB-09, FR-ONB-10).
package onboarding

import (
	"context"
	"errors"
	"fmt"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

var ErrAlreadyCompleted = errors.New("onboarding already completed")

// ErrKeyRequired guards direct callers: the zero Key would make idempotency.Run skip the replay.
var ErrKeyRequired = &auth.ValidationError{Fields: []auth.FieldError{{Field: "Idempotency-Key", Code: "INVALID"}}}

type Profile struct {
	Locale, BaseCurrency string
	Timezone             *string // nil keeps the stored one
	IncomeFrequency      string
	IncomeAnchor         *time.Time
}

type AccountInput struct {
	ClientRef string
	ParentRef *string             // clientRef of an earlier Wallet; makes this a Pocket
	Account   account.CreateInput // ParentID and Key are set by Complete
}

type EnvelopeInput struct {
	ClientRef string
	// CategoryCode is the category its spending takes by default; the wizard knows codes, not ids.
	CategoryCode *string
	Envelope     envelope.CreateInput
}

type Allocation struct {
	AccountRef, EnvelopeRef string
	AmountMinor             int64
}

// Bill is a monthly expense the wizard was given a due day for.
type Bill struct {
	Name, AccountRef, EnvelopeRef string
	AmountMinor                   int64
	DueDay                        int
}

type Input struct {
	Profile     Profile
	Accounts    []AccountInput
	Envelopes   []EnvelopeInput
	Allocations []Allocation
	Bills       []Bill
	// Assets counts what was sent; it must be 0 until its ticket ships.
	Assets int
}

type Ref struct {
	ClientRef string    `json:"clientRef"`
	ID        uuid.UUID `json:"id"`
}

type Result struct {
	Accounts  []Ref `json:"accounts"`
	Envelopes []Ref `json:"envelopes"`
}

// DemoKept is how long a demo lives once its user has set it up: as long as a session (BR-42, ADR-0072). The
// sample keeps the 24 hours it started with.
const DemoKept = auth.RefreshTTL

type Service struct {
	pool  *pgxpool.Pool
	cards *card.Service // nil leaves the member cards out of the sample
}

func NewService(pool *pgxpool.Pool) *Service {
	return &Service{pool: pool}
}

// WithCards lets the sample data hold member cards, whose numbers only the card service can seal.
func (s *Service) WithCards(c *card.Service) *Service {
	s.cards = c
	return s
}

// Complete sets the profile, creates the accounts and Budgets, allocates and marks the user onboarded,
// all in the transaction idempotency.Run opens: any error leaves nothing behind.
func (s *Service) Complete(ctx context.Context, userID uuid.UUID, key idempotency.Key, in Input) (Result, error) {
	if key.ID == uuid.Nil {
		return Result{}, ErrKeyRequired
	}
	out, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (Result, error) {
		// Validated inside Run, so a stored key answers first (replay or 422).
		p, err := validate(in)
		if err != nil {
			return Result{}, err
		}
		out, err := complete(ctx, q, userID, p)
		if err != nil {
			return Result{}, err
		}
		until := time.Now().Add(DemoKept)
		if err := q.ExtendDemo(ctx, store.ExtendDemoParams{ID: userID, Until: &until}); err != nil {
			return Result{}, fmt.Errorf("extend demo: %w", err)
		}
		return out, nil
	})
	if err != nil {
		return Result{}, fmt.Errorf("onboarding: complete: %w", err)
	}
	return out, nil
}

// plan is a validated Input: normalised items plus what the transaction needs to resolve references.
type plan struct {
	in      Input
	anchor  pgtype.Date
	parent  map[string]string // Pocket ref -> Wallet ref
	lines   map[string][]Allocation
	byOrder []string // allocation account refs in first-seen order
}

func validate(in Input) (plan, error) {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }
	prefixed := func(prefix string, err error) {
		var ve *auth.ValidationError
		if errors.As(err, &ve) {
			for _, f := range ve.Fields {
				bad(prefix+f.Field, f.Code)
			}
		}
	}
	p := plan{in: in, parent: map[string]string{}, lines: map[string][]Allocation{}}

	pr := in.Profile
	prof := auth.ProfileUpdate{Locale: &pr.Locale, Timezone: pr.Timezone, IncomeFrequency: &pr.IncomeFrequency}
	if pr.IncomeAnchor != nil {
		p.anchor = pgtype.Date{Time: *pr.IncomeAnchor, Valid: true}
	}
	profFields := prof.Check()
	prefixed("profile.", &auth.ValidationError{Fields: profFields})
	freqBad := slices.ContainsFunc(profFields, func(f auth.FieldError) bool { return f.Field == "incomeFrequency" })
	if _, err := auth.IncomeAnchor(&pr.IncomeFrequency, p.anchor); err != nil && !freqBad {
		prefixed("profile.", err)
	}
	if pr.IncomeFrequency == "DAILY" {
		p.anchor = pgtype.Date{}
	}
	if pr.BaseCurrency != "IDR" && pr.BaseCurrency != "USD" {
		bad("profile.baseCurrency", "INVALID")
	}
	if in.Assets > 0 {
		bad("assets", "NOT_ALLOWED")
	}

	if len(in.Accounts) == 0 {
		bad("accounts", "REQUIRED")
	}
	p.in.Accounts = make([]AccountInput, len(in.Accounts))
	budgeted := map[string]bool{} // every account ref so far -> whether it takes Budgets
	hasPockets := map[string]bool{}
	for i, a := range in.Accounts {
		at := fmt.Sprintf("accounts[%d].", i)
		if a.ParentRef != nil {
			_, known := budgeted[*a.ParentRef]
			switch _, pocket := p.parent[*a.ParentRef]; {
			case pocket:
				bad(at+"parentRef", "NOT_A_WALLET")
			case !known:
				bad(at+"parentRef", "UNKNOWN")
			}
			// A placeholder parent selects the Pocket rules; CreateTx gets the real id.
			placeholder := uuid.Nil
			a.Account.ParentID = &placeholder
		}
		checkRef(a.ClientRef, at+"clientRef", budgeted, bad)
		norm, err := account.ValidateCreate(a.Account)
		prefixed(at, err)
		a.Account = norm
		if a.ParentRef != nil {
			p.parent[a.ClientRef] = *a.ParentRef
			budgeted[a.ClientRef] = budgeted[*a.ParentRef]
			hasPockets[*a.ParentRef] = true
		} else {
			budgeted[a.ClientRef] = a.Account.IsBudgeted != nil && *a.Account.IsBudgeted
		}
		p.in.Accounts[i] = a
	}
	for i, a := range p.in.Accounts {
		// A Pocket takes over its Wallet's money, so a Wallet's opening balance would move silently.
		if hasPockets[a.ClientRef] && a.ParentRef == nil && a.Account.OpeningBalanceMinor != 0 {
			bad(fmt.Sprintf("accounts[%d].openingBalanceMinor", i), "NOT_ALLOWED")
		}
	}

	p.in.Envelopes = make([]EnvelopeInput, len(in.Envelopes))
	envelopes := map[string]bool{}
	for i, e := range in.Envelopes {
		at := fmt.Sprintf("envelopes[%d].", i)
		checkRef(e.ClientRef, at+"clientRef", envelopes, bad)
		envelopes[e.ClientRef] = true
		norm, err := envelope.ValidateCreate(e.Envelope)
		prefixed(at, err)
		e.Envelope = norm
		p.in.Envelopes[i] = e
	}

	seen := map[[2]string]bool{}
	for i, l := range in.Allocations {
		at := fmt.Sprintf("allocations[%d].", i)
		switch b, known := budgeted[l.AccountRef]; {
		case !known:
			bad(at+"accountRef", "UNKNOWN")
		case !b:
			bad(at+"accountRef", "NOT_BUDGETED")
		case hasPockets[l.AccountRef]:
			bad(at+"accountRef", "HAS_POCKETS")
		}
		switch pair := [2]string{l.AccountRef, l.EnvelopeRef}; {
		case !envelopes[l.EnvelopeRef]:
			bad(at+"envelopeRef", "UNKNOWN")
		case seen[pair]:
			bad(at+"envelopeRef", "DUPLICATE")
		default:
			seen[pair] = true
		}
		if l.AmountMinor < 1 || l.AmountMinor > ledger.MaxAmountMinor {
			bad(at+"amountMinor", "INVALID")
		}
		if _, ok := p.lines[l.AccountRef]; !ok {
			p.byOrder = append(p.byOrder, l.AccountRef)
		}
		p.lines[l.AccountRef] = append(p.lines[l.AccountRef], l)
	}

	for i, b := range in.Bills {
		at := fmt.Sprintf("recurringItems[%d].", i)
		for _, f := range recurring.CheckMonthlyBill(b.Name, b.AmountMinor, b.DueDay) {
			bad(at+f.Field, f.Code)
		}
		switch budgets, known := budgeted[b.AccountRef]; {
		case !known:
			bad(at+"accountRef", "UNKNOWN")
		case !budgets:
			bad(at+"accountRef", "NOT_BUDGETED")
		case hasPockets[b.AccountRef]:
			bad(at+"accountRef", "HAS_POCKETS")
		}
		if !envelopes[b.EnvelopeRef] {
			bad(at+"envelopeRef", "UNKNOWN")
		}
	}

	if len(fields) > 0 {
		return plan{}, &auth.ValidationError{Fields: fields}
	}
	return p, nil
}

func checkRef(ref, field string, taken map[string]bool, bad func(field, code string)) {
	switch _, dup := taken[ref]; {
	case ref == "":
		bad(field, "REQUIRED")
	case dup:
		bad(field, "DUPLICATE")
	}
}

func complete(ctx context.Context, q *store.Queries, userID uuid.UUID, p plan) (Result, error) {
	// The lock PATCH /me and account create take, so profile writes and limit checks serialise.
	if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
		return Result{}, fmt.Errorf("lock user: %w", err)
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return Result{}, fmt.Errorf("get user: %w", err)
	}
	if user.IsOnboarded {
		return Result{}, ErrAlreadyCompleted
	}
	pr := p.in.Profile
	// Written before the accounts: a budgeted Wallet is checked against the new base currency.
	if err := q.UpdateUserSetup(ctx, store.UpdateUserSetupParams{
		ID: userID, Locale: pr.Locale, BaseCurrency: pr.BaseCurrency, Timezone: pr.Timezone,
		IncomeFrequency: &pr.IncomeFrequency, IncomeAnchor: p.anchor,
	}); err != nil {
		return Result{}, fmt.Errorf("update profile: %w", err)
	}

	ids := map[string]uuid.UUID{}
	// Wallets first, so every Pocket finds its parent's id.
	for _, pockets := range []bool{false, true} {
		for _, a := range p.in.Accounts {
			if (a.ParentRef != nil) != pockets {
				continue
			}
			in := a.Account
			if pockets {
				parent := ids[*a.ParentRef]
				in.ParentID = &parent
			}
			out, err := account.CreateTx(ctx, q, userID, in)
			if err != nil {
				return Result{}, err
			}
			ids[a.ClientRef] = out.ID
		}
	}
	res := Result{Accounts: make([]Ref, len(p.in.Accounts)), Envelopes: make([]Ref, len(p.in.Envelopes))}
	for i, a := range p.in.Accounts {
		res.Accounts[i] = Ref{ClientRef: a.ClientRef, ID: ids[a.ClientRef]}
	}

	envIDs := map[string]uuid.UUID{}
	for i, e := range p.in.Envelopes {
		if e.CategoryCode != nil {
			field := fmt.Sprintf("envelopes[%d].categoryCode", i)
			id, err := q.GetCategoryIDByCode(ctx, *e.CategoryCode)
			if errors.Is(err, pgx.ErrNoRows) {
				return Result{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: field, Code: "UNKNOWN"}}}
			}
			if err != nil {
				return Result{}, fmt.Errorf("category by code: %w", err)
			}
			if err := category.Check(ctx, q, &id, "EXPENSE", field); err != nil {
				return Result{}, err
			}
			e.Envelope.DefaultCategoryID = &id
		}
		out, err := envelope.CreateTx(ctx, q, userID, e.Envelope)
		if err != nil {
			return Result{}, err
		}
		envIDs[e.ClientRef] = out.ID
		res.Envelopes[i] = Ref{ClientRef: e.ClientRef, ID: out.ID}
	}

	at := time.Now()
	for _, ref := range p.byOrder {
		// The rows were inserted by this transaction, so the lock waits for no one; it reads the current row.
		root := ref
		if parent, ok := p.parent[ref]; ok {
			root = parent
		}
		rows, err := q.LockAccountTree(ctx, store.LockAccountTreeParams{UserID: userID, ID: ids[root]})
		if err != nil {
			return Result{}, fmt.Errorf("lock account: %w", err)
		}
		var acc *store.Account
		for i := range rows {
			if rows[i].ID == ids[ref] {
				acc = &rows[i]
			}
		}
		if acc == nil {
			return Result{}, fmt.Errorf("allocation account %q not found in its tree", ref)
		}
		lines := make([]ledger.AllocationLine, len(p.lines[ref]))
		for i, l := range p.lines[ref] {
			lines[i] = ledger.AllocationLine{EnvelopeID: envIDs[l.EnvelopeRef], AmountMinor: l.AmountMinor}
		}
		if _, err := ledger.Allocate(ctx, q, userID, user.IsDemo, *acc, lines, at); err != nil {
			return Result{}, err
		}
	}

	for _, b := range p.in.Bills {
		env := envIDs[b.EnvelopeRef]
		if _, err := recurring.CreateMonthlyBillTx(ctx, q, userID, recurring.CreateInput{
			Name: b.Name, AmountMinor: b.AmountMinor, AccountID: ids[b.AccountRef], EnvelopeID: &env,
		}, b.DueDay, at); err != nil {
			return Result{}, err
		}
	}

	if err := q.MarkUserOnboarded(ctx, userID); err != nil {
		return Result{}, fmt.Errorf("mark onboarded: %w", err)
	}
	return res, nil
}
