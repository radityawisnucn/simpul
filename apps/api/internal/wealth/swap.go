package wealth

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"math/big"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// SwapInput moves units of one holding into another. The versions are the ones the user saw.
type SwapInput struct {
	FromID, ToID             uuid.UUID
	FromVersion, ToVersion   int64
	FromQuantity, ToQuantity string
}

type SwapResult struct{ From, To Asset }

// Swap takes from one asset and adds to another in one transaction (ADR-0039). The stale version of a repeated
// request is ErrVersionConflict, so it cannot swap twice.
func (s *Service) Swap(ctx context.Context, userID uuid.UUID, in SwapInput) (SwapResult, error) {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }
	if in.FromID == in.ToID {
		bad("toId", "INVALID")
	}
	out, err := ParseQuantity(in.FromQuantity)
	if err != nil || out.IsZero() {
		bad("fromQuantity", "INVALID")
	}
	arrives, err := ParseQuantity(in.ToQuantity)
	if err != nil || arrives.IsZero() {
		bad("toQuantity", "INVALID")
	}
	if len(fields) > 0 {
		return SwapResult{}, &auth.ValidationError{Fields: fields}
	}

	var res SwapResult
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		from, to, err := lockPair(ctx, q, userID, in.FromID, in.ToID)
		if err != nil {
			return err
		}
		switch {
		case from.IsArchived || to.IsArchived:
			return ErrArchived
		case from.Version != in.FromVersion || to.Version != in.ToVersion:
			return ErrVersionConflict
		}
		for _, side := range []struct {
			field string
			row   store.LockAssetRow
		}{{"fromId", from}, {"toId", to}} {
			if !hasUnits(side.row) {
				bad(side.field, "NOT_ALLOWED")
			}
		}
		left, err := remaining(from, out)
		if err != nil {
			return err
		}
		if left == nil {
			bad("fromQuantity", "INSUFFICIENT")
		}
		if len(fields) > 0 {
			return &auth.ValidationError{Fields: fields}
		}

		toFields := rowFields(to)
		if err := receive(&toFields, arrives); err != nil {
			return err
		}
		if res.To, err = write(ctx, q, userID, to, toFields); err != nil {
			return err
		}
		res.From, err = keep(ctx, q, userID, from, left)
		return err
	})
	if err != nil {
		return SwapResult{}, fmt.Errorf("wealth: swap: %w", err)
	}
	return res, nil
}

// hasUnits is false for a deposit and a debt, which are one amount.
func hasUnits(r store.LockAssetRow) bool { return r.AssetClass != "DEPOSIT" && r.AssetClass != "DEBT" }

// remaining is what a locked asset holds after out is taken; nil when it holds less.
func remaining(r store.LockAssetRow, out Decimal) (*big.Rat, error) {
	held, err := ParseQuantity(r.Quantity)
	if err != nil {
		return nil, fmt.Errorf("stored quantity: %w", err)
	}
	left := new(big.Rat).Sub(held.r, out.r)
	if left.Sign() < 0 {
		return nil, nil
	}
	return left, nil
}

// keep stores what is left of a locked asset. Nothing left archives it with its last quantity, which must stay
// above zero.
func keep(ctx context.Context, q *store.Queries, userID uuid.UUID, r store.LockAssetRow, left *big.Rat) (Asset, error) {
	if left.Sign() > 0 {
		f := rowFields(r)
		f.quantity = Decimal{r: left, scale: quantityScale}.String()
		return write(ctx, q, userID, r, f)
	}
	if err := q.ArchiveAsset(ctx, store.ArchiveAssetParams{ID: r.ID, UserID: userID}); err != nil {
		return Asset{}, fmt.Errorf("archive: %w", err)
	}
	row, err := q.LockAsset(ctx, store.LockAssetParams{ID: r.ID, UserID: userID})
	if err != nil {
		return Asset{}, fmt.Errorf("read back: %w", err)
	}
	return toAsset(store.ListAssetsRow(row))
}

// lockOne locks an asset of the user.
func lockOne(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (store.LockAssetRow, error) {
	row, err := q.LockAsset(ctx, store.LockAssetParams{ID: id, UserID: userID})
	if errors.Is(err, pgx.ErrNoRows) {
		return row, ErrNotFound
	}
	if err != nil {
		return row, fmt.Errorf("lock: %w", err)
	}
	return row, nil
}

// lockPair locks both rows in ascending id order, so two opposite swaps cannot wait for each other.
func lockPair(ctx context.Context, q *store.Queries, userID, fromID, toID uuid.UUID) (from, to store.LockAssetRow, err error) {
	if bytes.Compare(fromID[:], toID[:]) < 0 {
		if from, err = lockOne(ctx, q, userID, fromID); err == nil {
			to, err = lockOne(ctx, q, userID, toID)
		}
		return from, to, err
	}
	if to, err = lockOne(ctx, q, userID, toID); err == nil {
		from, err = lockOne(ctx, q, userID, fromID)
	}
	return from, to, err
}

// receive adds units bought at the current price: the average price becomes the weighted one.
func receive(f *fields, units Decimal) error {
	held, err := ParseQuantity(f.quantity)
	if err != nil {
		return fmt.Errorf("stored quantity: %w", err)
	}
	total := new(big.Rat).Add(held.r, units.r)
	if f.avg != nil {
		avg, err := ParsePrice(*f.avg)
		if err != nil {
			return fmt.Errorf("stored average: %w", err)
		}
		price, err := ParsePrice(f.price)
		if err != nil {
			return fmt.Errorf("stored price: %w", err)
		}
		cost := new(big.Rat).Mul(held.r, avg.r)
		cost.Add(cost, new(big.Rat).Mul(units.r, price.r))
		s := roundPrice(cost.Quo(cost, total)).String()
		f.avg = &s
	}
	f.quantity = Decimal{r: total, scale: quantityScale}.String()
	return nil
}

// roundPrice rounds half to even at the decimals a price has.
func roundPrice(r *big.Rat) Decimal {
	unit := new(big.Int).Exp(big.NewInt(10), big.NewInt(priceScale), nil)
	n := fx.RoundHalfEven(new(big.Rat).Mul(r, new(big.Rat).SetInt(unit)))
	return Decimal{r: new(big.Rat).SetFrac(n, unit), scale: priceScale}
}

// write validates f as a whole and stores it over a locked row; the price did not change, so its date stays.
func write(ctx context.Context, q *store.Queries, userID uuid.UUID, cur store.LockAssetRow, f fields) (Asset, error) {
	c, err := f.check()
	if err != nil {
		return Asset{}, err
	}
	f = c.f
	row, err := q.UpdateAsset(ctx, store.UpdateAssetParams{
		ID: cur.ID, UserID: userID, Version: cur.Version, Name: f.name, Symbol: f.symbol, Quantity: f.quantity,
		AvgBuyPrice: f.avg, CurrentPrice: f.price, MaturityDate: pgDate(f.maturity), InterestRatePct: f.rate,
		Note: f.note, PriceUpdatedAt: cur.PriceUpdatedAt,
	})
	if err != nil {
		return Asset{}, fmt.Errorf("update: %w", err)
	}
	return toAsset(store.ListAssetsRow(row))
}
