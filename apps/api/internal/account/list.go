package account

import (
	"context"
	"fmt"
	"sort"
	"strings"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type Group struct {
	InstitutionCode *string
	InstitutionName string
	Accounts        []Account
	Subtotals       []Money
}

type List struct {
	Groups []Group
	Totals []Money
}

// List returns the user's Wallets grouped by institution, with Pockets nested (spec 9.3).
func (s *Service) List(ctx context.Context, userID uuid.UUID, includeArchived bool) (List, error) {
	rows, err := store.New(s.pool).ListAccounts(ctx, store.ListAccountsParams{UserID: userID, IncludeArchived: includeArchived})
	if err != nil {
		return List{}, fmt.Errorf("account: list: %w", err)
	}

	pockets := make(map[uuid.UUID][]store.Account)
	for _, r := range rows {
		if r.ParentAccountID != nil {
			pockets[*r.ParentAccountID] = append(pockets[*r.ParentAccountID], r)
		}
	}

	out := List{Groups: []Group{}, Totals: []Money{}}
	byKey := make(map[string]int)
	groupSums := []map[string]int64{}
	totals := make(map[string]int64)
	for _, r := range rows {
		if r.ParentAccountID != nil {
			continue
		}
		w := withPockets(r, pockets[r.ID], true)
		key := strings.ToLower(r.InstitutionName)
		i, ok := byKey[key]
		if !ok {
			i = len(out.Groups)
			byKey[key] = i
			out.Groups = append(out.Groups, Group{InstitutionCode: r.InstitutionCode, InstitutionName: r.InstitutionName})
			groupSums = append(groupSums, map[string]int64{})
		}
		out.Groups[i].Accounts = append(out.Groups[i].Accounts, w)
		groupSums[i][w.Currency] += w.Balance.AmountMinor
		totals[w.Currency] += w.Balance.AmountMinor
	}
	for i := range out.Groups {
		out.Groups[i].Subtotals = sortedMoney(groupSums[i])
	}
	out.Totals = sortedMoney(totals)
	return out, nil
}

// Get returns one account by id with its cells; archived accounts stay readable.
func (s *Service) Get(ctx context.Context, userID, id uuid.UUID) (Account, error) {
	q := store.New(s.pool)
	rows, err := q.ListAccountTree(ctx, store.ListAccountTreeParams{UserID: userID, ID: id})
	if err != nil {
		return Account{}, fmt.Errorf("account: get: %w", err)
	}
	out, err := assemble(rows, id)
	if err != nil {
		return Account{}, err
	}
	cells, err := q.ListCells(ctx, userID)
	if err != nil {
		return Account{}, fmt.Errorf("account: get cells: %w", err)
	}
	addCells(&out, cells)
	for i := range out.Pockets {
		addCells(&out.Pockets[i], cells)
	}
	return out, nil
}

// addCells gives a its own cells; a Wallet with Pockets has none of its own (INV-9).
func addCells(a *Account, all []store.ListCellsRow) {
	a.Cells = []Cell{}
	for _, c := range all {
		if c.AccountID == a.ID {
			a.Cells = append(a.Cells, Cell{
				EnvelopeID: c.EnvelopeID,
				Balance:    Money{AmountMinor: c.BalanceMinor, Currency: c.Currency},
			})
		}
	}
}

// assemble builds the target from tree rows (the account plus its direct children).
func assemble(rows []store.Account, id uuid.UUID) (Account, error) {
	var target *store.Account
	var children []store.Account
	for i := range rows {
		if rows[i].ID == id {
			target = &rows[i]
		} else {
			children = append(children, rows[i])
		}
	}
	if target == nil {
		return Account{}, ErrNotFound
	}
	if target.ParentAccountID != nil {
		return toAccount(*target), nil
	}
	return withPockets(*target, children, false), nil
}

// withPockets nests the children under a Wallet and sets its balance to the sum of its active Pockets
// when it has any (BR-48); with only archived ones it keeps its own balance.
func withPockets(wallet store.Account, children []store.Account, keepArchived bool) Account {
	a := toAccount(wallet)
	var sum int64
	active := false
	for _, c := range children {
		if c.IsArchived && !keepArchived {
			continue
		}
		a.Pockets = append(a.Pockets, toAccount(c))
		if !c.IsArchived {
			active = true
			sum += c.BalanceMinor
		}
	}
	if active {
		a.Balance.AmountMinor = sum
	}
	return a
}

func sortedMoney(sums map[string]int64) []Money {
	out := make([]Money, 0, len(sums))
	for cur, amt := range sums {
		out = append(out, Money{AmountMinor: amt, Currency: cur})
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Currency < out[j].Currency })
	return out
}
