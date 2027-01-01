package httpapi

import (
	"context"
	"encoding/json"
	"net/http"
	"strings"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

type JournalService interface {
	Amend(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in ledger.AmendInput) (ledger.TransferResult, error)
	Adjust(ctx context.Context, userID uuid.UUID, key idempotency.Key, accountID uuid.UUID, in ledger.AdjustInput) (ledger.TransferResult, error)
	Reverse(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID) (ledger.TransferResult, error)
	Get(ctx context.Context, userID, id uuid.UUID) (ledger.JournalDetail, error)
	Edit(ctx context.Context, userID, id uuid.UUID, in ledger.EditInput) (ledger.JournalDetail, error)
	List(ctx context.Context, userID uuid.UUID, f ledger.HistoryFilter) (ledger.HistoryPage, error)
	Income(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EntryInput) (ledger.Result, error)
	Expense(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EntryInput) (ledger.Result, error)
	EnvelopeTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EnvelopeTransferInput) (ledger.TransferResult, error)
	AccountTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.AccountTransferInput) (ledger.TransferResult, error)
	LastAllocation(ctx context.Context, userID, accountID uuid.UUID) (ledger.LastAllocation, error)
	AllocateJournal(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.AllocateInput) (ledger.JournalDetail, error)
	FxTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.FxTransferInput) (ledger.TransferResult, error)
}

func deref[T any](p *T) T {
	var zero T
	if p == nil {
		return zero
	}
	return *p
}

func toPostings(in []ledger.Posting) []JournalPosting {
	out := make([]JournalPosting, len(in))
	for i, p := range in {
		out[i] = JournalPosting{AccountId: p.AccountID, EnvelopeId: p.EnvelopeID, AmountMinor: p.AmountMinor, Currency: Currency(p.Currency)}
	}
	return out
}

func toJournalResult(r ledger.Result) JournalResult {
	warnings := make([]JournalResultWarnings, len(r.Warnings))
	for i, w := range r.Warnings {
		warnings[i] = JournalResultWarnings(w)
	}
	out := JournalResult{
		Journal:  Journal{Id: r.Journal.ID, Type: JournalType(r.Journal.Type), OccurredAt: r.Journal.OccurredAt, Note: r.Journal.Note, FxRate: r.Journal.FxRate, Postings: toPostings(r.Journal.Postings)},
		Warnings: warnings,
	}
	out.Balances.Account = AccountBalance{Id: r.Account.ID, BalanceMinor: r.Account.BalanceMinor}
	if r.Cell != nil {
		out.Balances.Cell = &CellBalance{AccountId: r.Cell.AccountID, EnvelopeId: r.Cell.EnvelopeID, BalanceMinor: r.Cell.BalanceMinor}
	}
	return out
}

func (s *server) ListJournals(ctx context.Context, req ListJournalsRequestObject) (ListJournalsResponseObject, error) {
	p := req.Params
	f := ledger.HistoryFilter{AccountID: p.AccountId, EnvelopeID: p.EnvelopeId, Limit: p.Limit}
	if p.Type != nil {
		f.Type = *p.Type
	}
	if p.From != nil {
		f.From = &p.From.Time
	}
	if p.To != nil {
		f.To = &p.To.Time
	}
	if p.SpentOn != nil {
		f.SpentOn = strings.Split(*p.SpentOn, ",")
	}
	if p.EarnedOn != nil {
		f.EarnedOn = strings.Split(*p.EarnedOn, ",")
	}
	if p.Q != nil {
		f.Search = *p.Q
	}
	if p.QCategories != nil {
		f.SearchCategories = strings.Split(*p.QCategories, ",")
	}
	if p.Cursor != nil {
		f.Cursor = *p.Cursor
	}
	page, err := s.deps.Journals.List(ctx, userIDFrom(ctx), f)
	if err != nil {
		return nil, err
	}
	items := make([]JournalListItem, len(page.Items))
	for i, it := range page.Items {
		items[i] = JournalListItem{
			Id: it.ID, Type: JournalListItemType(it.Type), OccurredAt: it.OccurredAt, Note: it.Note, Postings: toPostings(it.Postings),
			ReversedAt: it.ReversedAt, ReversalOf: it.ReversalOf, RunningBalanceMinor: it.RunningBalanceMinor,
			OriginalAmountMinor: it.OriginalAmountMinor, OriginalCurrency: it.OriginalCurrency,
		}
	}
	return ListJournals200JSONResponse{Body: JournalList{Items: items, NextCursor: page.NextCursor}}, nil
}

func (s *server) GetJournal(ctx context.Context, req GetJournalRequestObject) (GetJournalResponseObject, error) {
	d, err := s.deps.Journals.Get(ctx, userIDFrom(ctx), req.Id)
	if err != nil {
		return nil, err
	}
	return GetJournal200JSONResponse{Body: toJournalDetail(d)}, nil
}

// rawUUID reads a nullable id sent as raw JSON, so an absent field (set false) differs from null (set, nil).
func rawUUID(raw json.RawMessage, field string) (id *uuid.UUID, set bool, fe *auth.FieldError) {
	if len(raw) == 0 {
		return nil, false, nil
	}
	if err := json.Unmarshal(raw, &id); err != nil {
		return nil, true, &auth.FieldError{Field: field, Code: "INVALID"}
	}
	return id, true, nil
}

func (s *server) UpdateJournal(ctx context.Context, req UpdateJournalRequestObject) (UpdateJournalResponseObject, error) {
	var in ledger.EditInput
	var fields []auth.FieldError
	var fe *auth.FieldError
	in.CategoryID, in.SetCategory, fe = rawUUID(req.Body.CategoryId, "categoryId")
	if fe != nil {
		fields = append(fields, *fe)
	}
	switch raw := req.Body.Note; {
	case len(raw) == 0: // absent, unlike null, changes nothing
		if !in.SetCategory {
			fields = append(fields, auth.FieldError{Field: "note", Code: "REQUIRED"})
		}
	case json.Unmarshal(raw, &in.Note) != nil:
		fields = append(fields, auth.FieldError{Field: "note", Code: "INVALID"})
	default:
		in.SetNote = true
	}
	if len(fields) > 0 {
		return nil, &auth.ValidationError{Fields: fields}
	}
	d, err := s.deps.Journals.Edit(ctx, userIDFrom(ctx), req.Id, in)
	if err != nil {
		return nil, err
	}
	return UpdateJournal200JSONResponse{Body: toJournalDetail(d)}, nil
}

func toJournalDetail(d ledger.JournalDetail) JournalDetail {
	return JournalDetail{
		Id: d.ID, Type: JournalDetailType(d.Type), OccurredAt: d.OccurredAt, Note: d.Note, CategoryId: d.CategoryID, RecurringItemId: d.RecurringItemID, FxRate: d.FxRate, Postings: toPostings(d.Postings),
		CreatedAt: d.CreatedAt, ReversedAt: d.ReversedAt, ReversalOf: d.ReversalOf, ReversedBy: d.ReversedBy,
		AmendsId: d.AmendsID, AmendedBy: d.AmendedBy,
	}
}

func (s *server) ReverseJournal(ctx context.Context, req ReverseJournalRequestObject) (ReverseJournalResponseObject, error) {
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/journals/"+req.Id.String()+"/reverse", nil)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.Reverse(ctx, userIDFrom(ctx), key, req.Id)
	if err != nil {
		return nil, err
	}
	return ReverseJournal201JSONResponse{Body: toTransferResult(res)}, nil
}

func (s *server) AmendJournal(ctx context.Context, req AmendJournalRequestObject) (AmendJournalResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/journals/"+req.Id.String()+"/amend", b)
	if err != nil {
		return nil, err
	}
	in := ledger.AmendInput{
		AccountID: b.AccountId, EnvelopeID: b.EnvelopeId, FromAccountID: b.FromAccountId, FromEnvelopeID: b.FromEnvelopeId,
		ToAccountID: b.ToAccountId, ToEnvelopeID: b.ToEnvelopeId, AmountInMinor: deref(b.AmountInMinor), OccurredAt: b.OccurredAt, Note: b.Note,
		CategoryID: b.CategoryId,
	}
	if b.AmountMinor != nil {
		in.AmountMinor = *b.AmountMinor
	}
	if b.Lines != nil {
		in.Lines = toAllocationLines(*b.Lines)
	}
	res, err := s.deps.Journals.Amend(ctx, userIDFrom(ctx), key, req.Id, in)
	if err != nil {
		return nil, err
	}
	return AmendJournal201JSONResponse{Body: toTransferResult(res)}, nil
}

func (s *server) AdjustAccount(ctx context.Context, req AdjustAccountRequestObject) (AdjustAccountResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/accounts/"+req.Id.String()+"/adjust", b)
	if err != nil {
		return nil, err
	}
	if b.BalanceMinor == nil { // the generated field is a pointer so absent and 0 differ
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "balanceMinor", Code: "REQUIRED"}}}
	}
	res, err := s.deps.Journals.Adjust(ctx, userIDFrom(ctx), key, req.Id, ledger.AdjustInput{BalanceMinor: *b.BalanceMinor, Note: b.Note})
	if err != nil {
		return nil, err
	}
	return AdjustAccount201JSONResponse{Body: toTransferResult(res)}, nil
}

func (s *server) CreateIncome(ctx context.Context, req CreateIncomeRequestObject) (CreateIncomeResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/journals/income", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.Income(ctx, userIDFrom(ctx), key,
		ledger.EntryInput{AccountID: b.AccountId, AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note, CategoryID: b.CategoryId})
	if err != nil {
		return nil, err
	}
	return CreateIncome201JSONResponse{Body: toJournalResult(res)}, nil
}

func (s *server) CreateExpense(ctx context.Context, req CreateExpenseRequestObject) (CreateExpenseResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/journals/expense", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.Expense(ctx, userIDFrom(ctx), key,
		ledger.EntryInput{AccountID: b.AccountId, EnvelopeID: b.EnvelopeId, AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note, CategoryID: b.CategoryId})
	if err != nil {
		return nil, err
	}
	return CreateExpense201JSONResponse{Body: toJournalResult(res)}, nil
}
