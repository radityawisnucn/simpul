package envelope

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// UpdateInput patches the fields that are set. TargetMinor 0 removes the target, its date and its parts.
type UpdateInput struct {
	Version     int64
	Name, Kind  *string
	Icon, Color *string
	Period      *string
	LimitMinor  *int64
	TargetMinor *int64
	TargetDate  *time.Time
	TargetParts *[]GoalPart // replaces them all
	SortOrder   *int32

	// DefaultCategoryID is applied only when SetDefaultCategory is on; nil then clears it.
	DefaultCategoryID  *uuid.UUID
	SetDefaultCategory bool
}

// changesIdentity says whether the patch touches what Free Funds may not change (FR-ENV-01).
func (in UpdateInput) changesIdentity() bool {
	return in.Name != nil || in.Kind != nil || in.Period != nil || in.LimitMinor != nil ||
		in.TargetMinor != nil || in.TargetDate != nil || in.TargetParts != nil || in.SetDefaultCategory
}

func (in UpdateInput) apply(row store.Envelope, parts []GoalPart) fields {
	f := fields{
		Name: row.Name, Kind: row.Kind, Icon: row.Icon, Color: row.Color, Period: row.BudgetPeriod,
		LimitMinor: row.BudgetLimitMinor, TargetMinor: row.TargetMinor, TargetDate: fromDate(row.TargetDate),
		TargetParts: parts,
	}
	set(&f.Name, in.Name)
	set(&f.Icon, in.Icon)
	set(&f.Color, in.Color)
	if in.Kind != nil {
		f.Kind = in.Kind
		if *in.Kind != "SAVINGS" {
			f.TargetMinor, f.TargetDate, f.TargetParts = nil, nil, nil
		}
	}
	if in.Period != nil {
		f.Period = *in.Period
		if f.Period == "NONE" {
			f.LimitMinor = nil
		}
	}
	if in.LimitMinor != nil {
		f.LimitMinor = in.LimitMinor
	}
	switch {
	case in.TargetMinor != nil && *in.TargetMinor == 0:
		f.TargetMinor, f.TargetDate, f.TargetParts = nil, nil, nil
	case in.TargetMinor != nil:
		f.TargetMinor = in.TargetMinor
	}
	// A date sent without any target is rejected by validate.
	if in.TargetDate != nil {
		f.TargetDate = in.TargetDate
	}
	if in.TargetParts != nil {
		f.TargetParts = *in.TargetParts
	}
	return f
}

func set(dst *string, v *string) {
	if v != nil {
		*dst = *v
	}
}

// Update patches an envelope under optimistic locking (FR-ENV-05).
func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Envelope, error) {
	var out []Envelope
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		row, err := lock(ctx, q, userID, id)
		switch {
		case err != nil:
			return err
		case row.IsArchived:
			return ErrArchived
		case in.Version != row.Version:
			return ErrVersionConflict
		case row.IsSystem && in.changesIdentity():
			return ErrSystem
		}
		old, err := toEnvelope(row)
		if err != nil {
			return err
		}
		f := in.apply(row, old.TargetParts)
		if err := f.validate(); err != nil {
			return err
		}
		parts, err := encodeParts(f.TargetParts)
		if err != nil {
			return err
		}
		defaultCategory := row.DefaultCategoryID
		if in.SetDefaultCategory {
			if err := category.Check(ctx, q, in.DefaultCategoryID, "EXPENSE", "defaultCategoryId"); err != nil {
				return err
			}
			defaultCategory = in.DefaultCategoryID
		}
		sortOrder := row.SortOrder
		if in.SortOrder != nil {
			sortOrder = *in.SortOrder
		}
		row, err = q.UpdateEnvelope(ctx, store.UpdateEnvelopeParams{
			Name: f.Name, Kind: f.Kind, Icon: f.Icon, Color: f.Color,
			BudgetPeriod: f.Period, BudgetLimitMinor: f.LimitMinor,
			TargetMinor: f.TargetMinor, TargetDate: toDate(f.TargetDate),
			SortOrder: sortOrder, DefaultCategoryID: defaultCategory, TargetParts: parts, ID: id, UserID: userID,
		})
		if err != nil {
			return err
		}
		e, err := toEnvelope(row)
		if err != nil {
			return err
		}
		out = []Envelope{e}
		_, err = s.fill(ctx, q, userID, out, false)
		return err
	})
	if isNameTaken(err) {
		return Envelope{}, ErrNameTaken
	}
	if err != nil {
		return Envelope{}, fmt.Errorf("envelope: update: %w", err)
	}
	return out[0], nil
}

// Archive needs every cell at zero (BR-12). It locks the user row, so no account appears
// meanwhile, then every account in the ledger's order, so a posting in flight is seen.
// The ledger must re-read is_archived after it has its account locks.
func (s *Service) Archive(ctx context.Context, userID, id uuid.UUID) error {
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
			return fmt.Errorf("lock user: %w", err)
		}
		if _, err := q.LockUserAccounts(ctx, userID); err != nil {
			return fmt.Errorf("lock accounts: %w", err)
		}
		row, err := lock(ctx, q, userID, id)
		switch {
		case err != nil:
			return err
		case row.IsSystem:
			return ErrSystem
		case row.IsArchived:
			return ErrArchived
		}
		used, err := q.EnvelopeHasNonZeroCell(ctx, store.EnvelopeHasNonZeroCellParams{UserID: userID, EnvelopeID: id})
		if err != nil {
			return fmt.Errorf("check cells: %w", err)
		}
		if used {
			return ErrNotEmpty
		}
		return q.ArchiveEnvelope(ctx, store.ArchiveEnvelopeParams{UserID: userID, ID: id})
	})
	if err != nil {
		return fmt.Errorf("envelope: archive: %w", err)
	}
	return nil
}

func lock(ctx context.Context, q *store.Queries, userID, id uuid.UUID) (store.Envelope, error) {
	row, err := q.LockEnvelope(ctx, store.LockEnvelopeParams{UserID: userID, ID: id})
	if errors.Is(err, pgx.ErrNoRows) {
		return store.Envelope{}, ErrNotFound
	}
	if err != nil {
		return store.Envelope{}, fmt.Errorf("lock envelope: %w", err)
	}
	return row, nil
}

func isNameTaken(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505" && pgErr.ConstraintName == "ux_envelopes_user_name"
}

func toDate(t *time.Time) pgtype.Date {
	if t == nil {
		return pgtype.Date{}
	}
	return pgtype.Date{Time: *t, Valid: true}
}

func fromDate(d pgtype.Date) *time.Time {
	if !d.Valid {
		return nil
	}
	return &d.Time
}

func toEnvelope(r store.Envelope) (Envelope, error) {
	var parts []GoalPart
	if err := json.Unmarshal(r.TargetParts, &parts); err != nil {
		return Envelope{}, fmt.Errorf("decode goal parts: %w", err)
	}
	return Envelope{
		ID: r.ID, Name: r.Name, IsSystem: r.IsSystem, Kind: r.Kind, Icon: r.Icon, Color: r.Color,
		Period: r.BudgetPeriod, LimitMinor: r.BudgetLimitMinor, TargetMinor: r.TargetMinor,
		TargetDate: fromDate(r.TargetDate), DefaultCategoryID: r.DefaultCategoryID, SortOrder: r.SortOrder, IsArchived: r.IsArchived,
		Version: r.Version, CreatedAt: r.CreatedAt,
		TargetParts: parts,
	}, nil
}
