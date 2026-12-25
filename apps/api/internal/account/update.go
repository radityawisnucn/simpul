package account

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type UpdateInput struct {
	Version                          int64
	Name, Color                      *string
	InstitutionCode, InstitutionName *string
	SortOrder                        *int32
	IsBudgeted                       *bool
	// CardDesign names the card art; empty goes back to the default.
	CardDesign *string
}

// Update patches an account under optimistic locking; every call bumps version (spec 9.3).
func (s *Service) Update(ctx context.Context, userID, id uuid.UUID, in UpdateInput) (Account, error) {
	in, err := validateUpdate(in)
	if err != nil {
		return Account{}, err
	}

	var out Account
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// A toggle must see every Pocket; the user lock comes before any account lock.
		if in.IsBudgeted != nil {
			if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
				return fmt.Errorf("lock user: %w", err)
			}
		}
		rows, err := q.LockAccountTree(ctx, store.LockAccountTreeParams{UserID: userID, ID: id})
		if err != nil {
			return fmt.Errorf("lock tree: %w", err)
		}
		var target *store.Account
		for i := range rows {
			if rows[i].ID == id {
				target = &rows[i]
			}
		}
		switch {
		case target == nil:
			return ErrNotFound
		case target.IsArchived:
			return ErrArchived
		case in.Version != target.Version:
			return ErrVersionConflict
		}

		params := store.UpdateAccountParams{
			Name: in.Name, Color: in.Color, SortOrder: in.SortOrder,
			ID: id, UserID: userID, Version: in.Version,
		}
		if target.ParentAccountID != nil {
			if err := pocketRestrictions(in); err != nil {
				return err
			}
		} else {
			if in.InstitutionCode != nil && in.InstitutionName == nil {
				return &auth.ValidationError{Fields: []auth.FieldError{{Field: "institutionName", Code: "REQUIRED"}}}
			}
			if in.InstitutionName != nil {
				params.SetInstitution = true
				params.InstitutionCode = in.InstitutionCode
				params.InstitutionName = *in.InstitutionName
			}
			if in.IsBudgeted != nil && *in.IsBudgeted != target.IsBudgeted {
				if err := checkToggle(ctx, q, userID, rows, target, *in.IsBudgeted); err != nil {
					return err
				}
				params.IsBudgeted = in.IsBudgeted
			}
		}

		if in.CardDesign != nil {
			params.SetCardDesign = true
			if *in.CardDesign != "" {
				params.CardDesign = in.CardDesign
			}
		}

		if _, err := q.UpdateAccount(ctx, params); err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				return ErrVersionConflict
			}
			return err
		}
		if target.ParentAccountID == nil && params.SetInstitution {
			err := q.SyncPocketsInstitution(ctx, store.SyncPocketsInstitutionParams{
				UserID: userID, ParentAccountID: &id,
				InstitutionCode: params.InstitutionCode, InstitutionName: params.InstitutionName,
			})
			if err != nil {
				return fmt.Errorf("sync pockets: %w", err)
			}
		}

		tree, err := q.ListAccountTree(ctx, store.ListAccountTreeParams{UserID: userID, ID: id})
		if err != nil {
			return fmt.Errorf("list tree: %w", err)
		}
		out, err = assemble(tree, id)
		return err
	})
	if isNameTaken(err) {
		return Account{}, ErrNameTaken
	}
	if err != nil {
		return Account{}, fmt.Errorf("account: update: %w", err)
	}
	return out, nil
}

// validateUpdate checks field formats that need no database and returns the trimmed input.
func validateUpdate(in UpdateInput) (UpdateInput, error) {
	var fields []auth.FieldError
	bad := func(field, code string) { fields = append(fields, auth.FieldError{Field: field, Code: code}) }

	if in.Name != nil {
		name := checkName(*in.Name, bad)
		in.Name = &name
	}
	checkColor(in.Color, bad)
	// Empty goes back to the default.
	if d := in.CardDesign; d != nil && *d != "" {
		checkCardDesign(*d, bad)
	}
	if in.InstitutionName != nil {
		name := checkInstitutionName(*in.InstitutionName, bad)
		in.InstitutionName = &name
	}
	in.InstitutionCode = checkInstitutionCode(in.InstitutionCode, bad)

	if len(fields) > 0 {
		return in, &auth.ValidationError{Fields: fields}
	}
	return in, nil
}

func checkCardDesign(d string, bad func(field, code string)) {
	if len(d) > maxCardDesignLen || !cardDesignRe.MatchString(d) {
		bad("cardDesign", "INVALID")
	}
}

// pocketRestrictions rejects the fields a Pocket inherits from its Wallet.
func pocketRestrictions(in UpdateInput) error {
	var fields []auth.FieldError
	if in.InstitutionName != nil {
		fields = append(fields, auth.FieldError{Field: "institutionName", Code: "NOT_ALLOWED"})
	}
	if in.InstitutionCode != nil {
		fields = append(fields, auth.FieldError{Field: "institutionCode", Code: "NOT_ALLOWED"})
	}
	if in.CardDesign != nil {
		fields = append(fields, auth.FieldError{Field: "cardDesign", Code: "NOT_ALLOWED"})
	}
	if in.IsBudgeted != nil {
		fields = append(fields, auth.FieldError{Field: "isBudgeted", Code: "NOT_ALLOWED"})
	}
	if len(fields) > 0 {
		return &auth.ValidationError{Fields: fields}
	}
	return nil
}

// checkCellsEmpty runs under the tree lock, which every cell write needs too.
func checkCellsEmpty(ctx context.Context, q *store.Queries, userID, id uuid.UUID) error {
	used, err := q.AccountTreeHasNonZeroCell(ctx, store.AccountTreeHasNonZeroCellParams{UserID: userID, ID: id})
	if err != nil {
		return fmt.Errorf("check cells: %w", err)
	}
	if used {
		return ErrAccountNotEmpty
	}
	return nil
}

// checkToggle guards a real is_budgeted change: balances and cells must be zero (BR-11).
func checkToggle(ctx context.Context, q *store.Queries, userID uuid.UUID, tree []store.Account, wallet *store.Account, on bool) error {
	for _, r := range tree {
		if !r.IsArchived && r.BalanceMinor != 0 {
			return ErrAccountNotEmpty
		}
	}
	if err := checkCellsEmpty(ctx, q, userID, wallet.ID); err != nil {
		return err
	}
	if !on {
		return nil
	}
	user, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return fmt.Errorf("get user: %w", err)
	}
	if wallet.Currency != user.BaseCurrency {
		return ErrCurrencyMismatch
	}
	return nil
}
