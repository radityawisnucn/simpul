package httpapi

import (
	"context"
	"net/http"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// toTransferResult always emits accounts, cells and warnings as arrays, never null.
func toTransferResult(r ledger.TransferResult) TransferResult {
	out := TransferResult{
		Journal:       toJournalResult(ledger.Result{Journal: r.Journal}).Journal,
		Warnings:      make([]TransferResultWarnings, len(r.Warnings)),
		ReferenceRate: r.ReferenceRate,
	}
	out.Balances.Accounts = make([]AccountBalance, len(r.Accounts))
	for i, a := range r.Accounts {
		out.Balances.Accounts[i] = AccountBalance{Id: a.ID, BalanceMinor: a.BalanceMinor}
	}
	out.Balances.Cells = make([]CellBalance, len(r.Cells))
	for i, c := range r.Cells {
		out.Balances.Cells[i] = CellBalance{AccountId: c.AccountID, EnvelopeId: c.EnvelopeID, BalanceMinor: c.BalanceMinor}
	}
	for i, w := range r.Warnings {
		out.Warnings[i] = TransferResultWarnings(w)
	}
	return out
}

func (s *server) CreateEnvelopeTransfer(ctx context.Context, req CreateEnvelopeTransferRequestObject) (CreateEnvelopeTransferResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/transfers/envelope", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.EnvelopeTransfer(ctx, userIDFrom(ctx), key, ledger.EnvelopeTransferInput{
		AccountID: b.AccountId, FromEnvelopeID: b.FromEnvelopeId, ToEnvelopeID: b.ToEnvelopeId,
		AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return CreateEnvelopeTransfer201JSONResponse{Body: toTransferResult(res)}, nil
}

func (s *server) CreateAccountTransfer(ctx context.Context, req CreateAccountTransferRequestObject) (CreateAccountTransferResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/transfers/account", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.AccountTransfer(ctx, userIDFrom(ctx), key, ledger.AccountTransferInput{
		FromAccountID: b.FromAccountId, FromEnvelopeID: b.FromEnvelopeId,
		ToAccountID: b.ToAccountId, ToEnvelopeID: b.ToEnvelopeId,
		AmountMinor: b.AmountMinor, OccurredAt: b.OccurredAt, Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return CreateAccountTransfer201JSONResponse{Body: toTransferResult(res)}, nil
}

func (s *server) CreateFxTransfer(ctx context.Context, req CreateFxTransferRequestObject) (CreateFxTransferResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/transfers/fx", b)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Journals.FxTransfer(ctx, userIDFrom(ctx), key, ledger.FxTransferInput{
		FromAccountID: b.FromAccountId, FromEnvelopeID: b.FromEnvelopeId,
		ToAccountID: b.ToAccountId, ToEnvelopeID: b.ToEnvelopeId,
		AmountOutMinor: b.AmountOutMinor, AmountInMinor: b.AmountInMinor, OccurredAt: b.OccurredAt, Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return CreateFxTransfer201JSONResponse{Body: toTransferResult(res)}, nil
}
