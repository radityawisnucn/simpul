package account

import (
	"context"
	"fmt"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Archive archives an account and its Pockets; a Pocket archives alone. The balance check runs after
// the tree lock so a concurrent posting cannot slip in between check and archive (the CHECK constraint
// would otherwise surface as a raw error).
func (s *Service) Archive(ctx context.Context, userID, id uuid.UUID) error {
	err := platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		// Holds back account creation, so no Pocket appears that the tree lock misses.
		if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
			return fmt.Errorf("lock user: %w", err)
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
		}
		for _, r := range rows {
			if !r.IsArchived && r.BalanceMinor != 0 {
				return ErrAccountNotEmpty
			}
		}
		if err := checkCellsEmpty(ctx, q, userID, id); err != nil {
			return err
		}
		if err := q.ArchiveAccountTree(ctx, store.ArchiveAccountTreeParams{UserID: userID, ID: id}); err != nil {
			return fmt.Errorf("archive tree: %w", err)
		}
		return nil
	})
	if err != nil {
		return fmt.Errorf("account: archive: %w", err)
	}
	return nil
}
