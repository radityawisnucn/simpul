package ledger

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	defaultPageSize = 20
	maxPageSize     = 100
	maxSearchRunes  = 140 // same as maxLength in openapi.yaml; a note holds 140 characters, so a longer search cannot match
	maxCursorLen    = 256 // same as maxLength in openapi.yaml; a real cursor is shorter
)

var journalTypes = []string{"INCOME", "EXPENSE", "ENVELOPE_TRANSFER", "ALLOCATION", "ACCOUNT_TRANSFER",
	"FX_TRANSFER", "ADJUSTMENT", "OPENING_BALANCE", "REVERSAL", "ASSET_SALE"}

// NoCategory is spending without a category in HistoryFilter.SpentOn.
const NoCategory = "none"

// HistoryFilter narrows the journal list (FR-TXN-04); zero values do not filter.
type HistoryFilter struct {
	AccountID  *uuid.UUID // a Wallet covers its Pockets
	EnvelopeID *uuid.UUID
	Type       string
	From, To   *time.Time // calendar days in the user's timezone, both inclusive
	SpentOn    []string   // spending under these category codes, NoCategory for without one (BR-49)
	EarnedOn   []string   // the same for income
	Search     string     // contained in the note or in the place of a posting, any case (ADR-0048)
	// With Search, journals under these category codes match too: names live in the app.
	SearchCategories []string
	Limit            *int   // 1 to 100, 20 when nil
	Cursor           string // NextCursor of the previous page
}

type HistoryItem struct {
	Journal
	ReversedAt *time.Time
	ReversalOf *uuid.UUID
	// Set on the newest journal of an amend chain: the amount of the first one (BR-07).
	OriginalAmountMinor *int64
	OriginalCurrency    *string
	// Balance of the filtered account after this journal (BR-45); nil without an account filter.
	RunningBalanceMinor *int64
}

type HistoryPage struct {
	Items      []HistoryItem
	NextCursor *string
}

// List returns one page of the user's journals, newest first. It takes no lock: postings never change.
func (s *Service) List(ctx context.Context, userID uuid.UUID, f HistoryFilter) (HistoryPage, error) {
	params, limit, err := historyParams(userID, f)
	if err != nil {
		return HistoryPage{}, err
	}
	q := store.New(s.pool)
	if err := ownsFilters(ctx, q, userID, f); err != nil {
		return HistoryPage{}, fmt.Errorf("ledger: list journals: %w", err)
	}
	rows, err := q.ListJournals(ctx, params)
	if err != nil {
		return HistoryPage{}, fmt.Errorf("ledger: list journals: %w", err)
	}

	page := HistoryPage{Items: []HistoryItem{}}
	if len(rows) > limit { // one row more than asked says there is a next page
		rows = rows[:limit]
		last := rows[limit-1]
		c := encodeCursor(position{last.OccurredAt, last.CreatedAt, last.Type != "REVERSAL", last.ID})
		page.NextCursor = &c
	}
	ids := make([]uuid.UUID, len(rows))
	index := make(map[uuid.UUID]int, len(rows))
	amended := false
	for i, r := range rows {
		ids[i], index[r.ID] = r.ID, i
		amended = amended || r.AmendsID != nil
		it := HistoryItem{
			Journal:    Journal{ID: r.ID, Type: r.Type, OccurredAt: r.OccurredAt, Note: r.Note, Postings: []Posting{}},
			ReversedAt: r.ReversedAt, ReversalOf: r.ReversalOf,
		}
		if f.AccountID != nil {
			it.RunningBalanceMinor = &rows[i].RunningBalanceMinor
		}
		page.Items = append(page.Items, it)
	}

	postings, err := q.ListPostingsByJournals(ctx, store.ListPostingsByJournalsParams{UserID: userID, JournalIds: ids})
	if err != nil {
		return HistoryPage{}, fmt.Errorf("ledger: list journals: postings: %w", err)
	}
	for _, p := range postings {
		it := &page.Items[index[p.JournalID]]
		it.Postings = append(it.Postings, Posting{AccountID: p.AccountID, EnvelopeID: p.EnvelopeID, AmountMinor: p.AmountMinor, Currency: p.Currency})
	}
	if !amended {
		return page, nil
	}
	originals, err := q.ListOriginalAmounts(ctx, store.ListOriginalAmountsParams{UserID: userID, JournalIds: ids})
	if err != nil {
		return HistoryPage{}, fmt.Errorf("ledger: list journals: original amounts: %w", err)
	}
	for i, o := range originals {
		it := &page.Items[index[o.NewestID]]
		it.OriginalAmountMinor, it.OriginalCurrency = &originals[i].AmountMinor, &originals[i].Currency
	}
	return page, nil
}

// historyParams checks everything that needs no database. It also returns the page size.
func historyParams(userID uuid.UUID, f HistoryFilter) (store.ListJournalsParams, int, error) {
	var fields []auth.FieldError
	bad := func(field string) { fields = append(fields, auth.FieldError{Field: field, Code: "INVALID"}) }
	p := store.ListJournalsParams{UserID: userID, AccountID: f.AccountID, EnvelopeID: f.EnvelopeID, FlowCodes: f.SpentOn, FlowType: "EXPENSE"}
	if f.EarnedOn != nil {
		if f.SpentOn != nil {
			bad("earnedOn")
		}
		p.FlowCodes, p.FlowType = f.EarnedOn, "INCOME"
	}

	limit := defaultPageSize
	if f.Limit != nil {
		limit = *f.Limit
	}
	if limit < 1 || limit > maxPageSize {
		bad("limit")
	}
	p.MaxRows = int32(limit) + 1

	if f.Type != "" {
		if !slices.Contains(journalTypes, f.Type) {
			bad("type")
		}
		p.Type = &f.Type
	}
	if f.From != nil {
		p.FromDate = pgtype.Date{Time: *f.From, Valid: true}
	}
	if f.To != nil {
		if f.From != nil && f.To.Before(*f.From) {
			bad("to")
		}
		p.ToDate = pgtype.Date{Time: *f.To, Valid: true}
	}
	if search := strings.TrimSpace(f.Search); search != "" {
		// Postgres text takes neither, so they would surface as a 500.
		if !utf8.ValidString(search) || strings.ContainsRune(search, 0) || utf8.RuneCountInString(search) > maxSearchRunes {
			bad("q")
		}
		p.Search, p.SearchCodes = &search, f.SearchCategories
	}
	if f.Cursor != "" {
		at, ok := decodeCursor(f.Cursor)
		if !ok || len(f.Cursor) > maxCursorLen {
			bad("cursor")
		}
		p.BeforeAt, p.BeforeCreatedAt, p.BeforeNotReversal, p.BeforeID = &at.occurred, &at.created, &at.notReversal, &at.id
	}
	if len(fields) > 0 {
		return p, 0, &auth.ValidationError{Fields: fields}
	}
	return p, limit, nil
}

// ownsFilters answers ErrNotFound for an account or envelope that is not the user's.
func ownsFilters(ctx context.Context, q *store.Queries, userID uuid.UUID, f HistoryFilter) error {
	if f.AccountID != nil {
		rows, err := q.ListAccountTree(ctx, store.ListAccountTreeParams{UserID: userID, ID: *f.AccountID})
		if err != nil {
			return fmt.Errorf("get account: %w", err)
		}
		if len(rows) == 0 {
			return ErrNotFound
		}
	}
	if f.EnvelopeID != nil {
		_, err := q.GetEnvelope(ctx, store.GetEnvelopeParams{UserID: userID, ID: *f.EnvelopeID})
		if errors.Is(err, pgx.ErrNoRows) {
			return ErrNotFound
		}
		if err != nil {
			return fmt.Errorf("get envelope: %w", err)
		}
	}
	return nil
}

// position is the history order key of one journal (BR-45), newest first.
type position struct {
	occurred, created time.Time
	notReversal       bool // at one instant a reversal comes before the rest
	id                uuid.UUID
}

// A cursor is the position of the last row of a page. Every query filters by user, so a forged one
// only moves the start inside the caller's own history.
func encodeCursor(p position) string {
	return base64.RawURLEncoding.EncodeToString([]byte(strings.Join([]string{
		p.occurred.UTC().Format(time.RFC3339Nano), p.created.UTC().Format(time.RFC3339Nano),
		strconv.FormatBool(p.notReversal), p.id.String(),
	}, " ")))
}

func decodeCursor(cursor string) (position, bool) {
	raw, err := base64.RawURLEncoding.DecodeString(cursor)
	if err != nil {
		return position{}, false
	}
	part := strings.Split(string(raw), " ")
	if len(part) != 4 {
		return position{}, false
	}
	var p position
	var errs [4]error
	p.occurred, errs[0] = time.Parse(time.RFC3339Nano, part[0])
	p.created, errs[1] = time.Parse(time.RFC3339Nano, part[1])
	p.notReversal, errs[2] = strconv.ParseBool(part[2])
	p.id, errs[3] = uuid.Parse(part[3])
	return p, errors.Join(errs[:]...) == nil
}
