package httpapi

import (
	"context"
	"net/http"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

type JournalService interface {
	Income(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EntryInput) (ledger.Result, error)
	Expense(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EntryInput) (ledger.Result, error)
	EnvelopeTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.EnvelopeTransferInput) (ledger.TransferResult, error)
	AccountTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in ledger.AccountTransferInput) (ledger.TransferResult, error)
}

func toJournalResult(r ledger.Result) JournalResult {
	postings := make([]JournalPosting, len(r.Journal.Postings))
	for i, p := range r.Journal.Postings {
		postings[i] = JournalPosting{AccountId: p.AccountID, EnvelopeId: p.EnvelopeID, AmountMinor: p.AmountMinor, Currency: Currency(p.Currency)}
	}
	warnings := make([]JournalResultWarnings, len(r.Warnings))
	for i, w := range r.Warnings {
		warnings[i] = JournalResultWarnings(w)
	}
	out := JournalResult{
		Journal:  Journal{Id: r.Journal.ID, Type: JournalType(r.Journal.Type), OccurredAt: r.Journal.OccurredAt, Note: r.Journal.Note, Postings: postings},
		Warnings: warnings,
	}
	out.Balances.Account = AccountBalance{Id: r.Account.ID, BalanceMinor: r.Account.BalanceMinor}
	if r.Cell != nil {
		out.Balances.Cell = &CellBalance{AccountId: r.Cell.AccountID, EnvelopeId: r.Cell.EnvelopeID, BalanceMinor: r.Cell.BalanceMinor}
	}
	return out
}

func (s *server) CreateIncome(ctx context.Context, req CreateIncomeRequestObject) (CreateIncomeResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/journals/income", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.Income(ctx, userIDFrom(ctx), key,
		ledger.EntryInput{AccountID: b.AccountId, AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note})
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
		ledger.EntryInput{AccountID: b.AccountId, EnvelopeID: b.EnvelopeId, AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note})
	if err != nil {
		return nil, err
	}
	return CreateExpense201JSONResponse{Body: toJournalResult(res)}, nil
}
