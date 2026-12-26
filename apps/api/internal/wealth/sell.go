package wealth

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// SellInput is units turned into money. AmountMinor is what was received, in the account's currency.
type SellInput struct {
	Version     int64
	Quantity    string
	AccountID   uuid.UUID
	AmountMinor int64
	Note        *string // the units and the asset when nil
}

// Sale is stored as the idempotent response.
type Sale struct {
	Asset               Asset
	JournalID           uuid.UUID
	AccountBalanceMinor int64
}

// Sell takes units off an asset and posts the proceeds as an ASSET_SALE, in one transaction (BR-52, ADR-0040).
// Lock order: key, demo user, account, asset row (ADR-0006).
func (s *Service) Sell(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in SellInput) (Sale, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (Sale, error) {
		units, err := ParseQuantity(in.Quantity)
		if err != nil || units.IsZero() {
			return Sale{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "quantity", Code: "INVALID"}}}
		}
		// Read before the account lock, for the note; the checks run on the locked row below.
		label, err := q.GetAssetLabel(ctx, store.GetAssetLabelParams{ID: id, UserID: userID})
		if errors.Is(err, pgx.ErrNoRows) {
			return Sale{}, ErrNotFound
		}
		if err != nil {
			return Sale{}, fmt.Errorf("get label: %w", err)
		}
		if in.Note == nil {
			name := label.Name
			if label.Symbol != nil {
				name = *label.Symbol
			}
			note := units.String() + " " + name
			in.Note = &note
		}

		var out Sale
		r, err := ledger.NewService(s.pool, s.clock).EntryTx(ctx, q, userID, "ASSET_SALE", ledger.EntryInput{
			AccountID: in.AccountID, AmountMinor: in.AmountMinor, OccurredAt: s.clock(), Note: in.Note,
		}, func(store.Account) error {
			cur, err := lockOne(ctx, q, userID, id)
			if err != nil {
				return err
			}
			switch {
			case cur.IsArchived:
				return ErrArchived
			case cur.Version != in.Version:
				return ErrVersionConflict
			case !hasUnits(cur):
				return &auth.ValidationError{Fields: []auth.FieldError{{Field: "id", Code: "NOT_ALLOWED"}}}
			}
			left, err := remaining(cur, units)
			if err != nil {
				return err
			}
			if left == nil {
				return &auth.ValidationError{Fields: []auth.FieldError{{Field: "quantity", Code: "INSUFFICIENT"}}}
			}
			out.Asset, err = keep(ctx, q, userID, cur, left)
			return err
		})
		if err != nil {
			return Sale{}, err
		}
		out.JournalID, out.AccountBalanceMinor = r.Journal.ID, r.Account.BalanceMinor
		return out, nil
	})
	if err != nil {
		return Sale{}, fmt.Errorf("wealth: sell: %w", err)
	}
	return res, nil
}
