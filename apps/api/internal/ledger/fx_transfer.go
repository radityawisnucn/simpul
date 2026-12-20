package ledger

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// FxTransferInput moves money between a USD and an IDR account: AmountOutMinor leaves the source in its
// currency, AmountInMinor arrives in the target's. A budgeted side without an envelope uses Free Funds.
type FxTransferInput struct {
	FromAccountID  uuid.UUID
	FromEnvelopeID *uuid.UUID
	ToAccountID    uuid.UUID
	ToEnvelopeID   *uuid.UUID
	AmountOutMinor int64
	AmountInMinor  int64
	OccurredAt     time.Time
	Note           *string
}

// FxTransfer posts an FX_TRANSFER: two postings in two currencies and the implied rate on the journal (BR-04).
// The rate deviation warning never blocks it (BR-33).
func (s *Service) FxTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in FxTransferInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		// Validated inside Run, so a stored key answers first: a replay must not fail on a moved clock.
		in, err := s.validateFx(in)
		if err != nil {
			return TransferResult{}, err
		}
		if in.FromAccountID == in.ToAccountID {
			return TransferResult{}, ErrSameSourceAndTarget
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return TransferResult{}, err
		}
		accts, err := lockLeaves(ctx, q, userID, in.FromAccountID, in.ToAccountID)
		if err != nil {
			return TransferResult{}, err
		}
		from, to := accts[0], accts[1]
		plan, err := s.planFx(ctx, q, from, to, in.AmountOutMinor, in.AmountInMinor, in.OccurredAt)
		if err != nil {
			return TransferResult{}, err
		}
		fromEnv, err := envelopeFor(ctx, q, userID, from, in.FromEnvelopeID)
		if err != nil {
			return TransferResult{}, err
		}
		toEnv, err := envelopeFor(ctx, q, userID, to, in.ToEnvelopeID)
		if err != nil {
			return TransferResult{}, err
		}
		j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "FX_TRANSFER", OccurredAt: in.OccurredAt, Note: in.Note, FxRate: &plan.implied})
		if err != nil {
			return TransferResult{}, err
		}
		res, err := write(ctx, q, userID, draft{j, []line{{from, fromEnv, -in.AmountOutMinor}, {to, toEnv, in.AmountInMinor}}})
		if err != nil {
			return TransferResult{}, err
		}
		plan.apply(&res)
		return res, nil
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: fx transfer: %w", err)
	}
	return res, nil
}

// validateFx checks what needs no database: the shared journal fields on the outgoing amount, then the incoming one.
func (s *Service) validateFx(in FxTransferInput) (FxTransferInput, error) {
	v, err := s.validate("TRANSFER", EntryInput{AmountMinor: in.AmountOutMinor, OccurredAt: in.OccurredAt, Note: in.Note})
	var fields []auth.FieldError
	if ve := (*auth.ValidationError)(nil); errors.As(err, &ve) {
		for _, f := range ve.Fields {
			if f.Field == "amountMinor" {
				f.Field = "amountOutMinor"
			}
			fields = append(fields, f)
		}
	} else if err != nil {
		return in, err
	}
	if in.AmountInMinor < 1 || in.AmountInMinor > MaxAmountMinor {
		fields = append(fields, auth.FieldError{Field: "amountInMinor", Code: "INVALID"})
	}
	if len(fields) > 0 {
		return in, &auth.ValidationError{Fields: fields}
	}
	in.Note = v.Note
	return in, nil
}

// fxPlan is what an FX journal stores and reports: its implied rate and the BR-33 verdict.
type fxPlan struct {
	implied   string
	reference *string // the reference rate of the journal's date; nil when none is stored
	warnings  []string
}

// planFx works out the implied rate of two amounts and judges it against the reference rate of the journal's
// date (BR-35: the latest on or before it, else the oldest stored). With no rate stored there is no warning.
func (s *Service) planFx(ctx context.Context, q *store.Queries, from, to store.Account, out, in int64, occurredAt time.Time) (fxPlan, error) {
	if from.Currency == to.Currency {
		return fxPlan{}, ErrSameCurrency
	}
	implied, err := fx.ImpliedRate(out, from.Currency, in, to.Currency)
	if err != nil {
		return fxPlan{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "amountInMinor", Code: "INVALID"}}}
	}
	plan := fxPlan{implied: implied.String(), warnings: []string{}}
	ref, err := fx.For(ctx, q, occurredAt, s.clock())
	if errors.Is(err, fx.ErrNoRate) {
		return plan, nil
	}
	if err != nil {
		return fxPlan{}, err
	}
	r := ref.Rate.String()
	plan.reference = &r
	if fx.Deviates(implied, ref.Rate) {
		plan.warnings = append(plan.warnings, WarningFxRateDeviation)
	}
	return plan, nil
}

// apply puts the plan on the result of the journal it was made for.
func (p fxPlan) apply(res *TransferResult) {
	res.Journal.FxRate = &p.implied
	res.ReferenceRate = p.reference
	res.Warnings = append(res.Warnings, p.warnings...)
}
