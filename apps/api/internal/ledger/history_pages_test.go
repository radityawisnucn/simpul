package ledger_test

import (
	"context"
	"slices"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// Pins BR-45 order, the per-row running balance and the amends_id folding over a mixed history, read page by
// page at several sizes and filters. The oracle is plain Go over the unfiltered list, so a rewrite of the
// ListJournals query has to match it row for row.
func TestList_PagesMatchOracle(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	wallet := newAccount(t, pool, user, true)
	other := newAccount(t, pool, user, true)

	incomeAt(t, svc, user, wallet, 5_000, now.Add(-10*time.Hour)) // before the Wallet has Pockets (INV-9)
	a, b := newPocket(t, pool, user, wallet), newPocket(t, pool, user, wallet)
	incomeAt(t, svc, user, a, 2_000, now.Add(-9*time.Hour))
	incomeAt(t, svc, user, b, 1_000, now.Add(-9*time.Hour))
	// Four journals at one instant, recorded in a different order than their ids sort.
	for i, acc := range []uuid.UUID{a, a, b, other} {
		rawJournal(t, pool, user, acc, "INCOME", int64(100*(i+1)), now.Add(-8*time.Hour), now.Add(-8*time.Hour).Add(time.Duration(-i)*time.Second), nil)
	}
	spent := expenseAt(t, svc, user, a, 700, now.Add(-7*time.Hour))
	amended, err := svc.Amend(ctx, user, noKey, spent, ledger.AmendInput{AccountID: &a, AmountMinor: 900, OccurredAt: now.Add(-7 * time.Hour)})
	if err != nil {
		t.Fatal(err)
	}
	voided := expenseAt(t, svc, user, b, 250, now.Add(-6*time.Hour))
	if _, err := svc.Reverse(ctx, user, noKey, voided); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.AccountTransfer(ctx, user, noKey, ledger.AccountTransferInput{
		FromAccountID: a, ToAccountID: b, AmountMinor: 300, OccurredAt: now.Add(-5 * time.Hour),
	}); err != nil {
		t.Fatal(err)
	}
	incomeAt(t, svc, user, other, 9_999, now.Add(-4*time.Hour))
	incomeAt(t, svc, user, a, 40, now.Add(-9*time.Hour-30*time.Minute)) // backdated, recorded last
	expenseAt(t, svc, user, b, 60, now)

	all := history(t, svc, user, ledger.HistoryFilter{})
	if all.NextCursor != nil || slices.Contains(ids(all), spent) || !slices.Contains(ids(all), amended.Journal.ID) {
		t.Fatalf("unfiltered list = %d items, next %v", len(all.Items), all.NextCursor)
	}
	// Oracle: ascending cumulative sum of the postings that belong to the account tree.
	oracle := func(tree ...uuid.UUID) map[uuid.UUID]int64 {
		out, sum := map[uuid.UUID]int64{}, int64(0)
		for _, it := range slices.Backward(all.Items) {
			touches := false
			for _, p := range it.Postings {
				if slices.Contains(tree, p.AccountID) {
					sum += p.AmountMinor
					touches = true
				}
			}
			if touches {
				out[it.ID] = sum
			}
		}
		return out
	}

	cases := []struct {
		name string
		f    ledger.HistoryFilter
		want []uuid.UUID // nil: every journal
		run  map[uuid.UUID]int64
	}{
		{"all", ledger.HistoryFilter{}, ids(all), nil},
		{"type", ledger.HistoryFilter{Type: "INCOME"}, nil, nil},
		{"wallet", ledger.HistoryFilter{AccountID: &wallet}, nil, oracle(wallet, a, b)},
		{"pocket", ledger.HistoryFilter{AccountID: &a}, nil, oracle(a)},
		{"other", ledger.HistoryFilter{AccountID: &other}, nil, oracle(other)},
		{"wallet+type", ledger.HistoryFilter{AccountID: &wallet, Type: "INCOME"}, nil, oracle(wallet, a, b)},
	}
	for _, c := range cases {
		whole := history(t, svc, user, withLimit(c.f, 100))
		if c.want != nil && !slices.Equal(ids(whole), c.want) {
			t.Fatalf("%s: whole = %v", c.name, ids(whole))
		}
		if c.run != nil {
			for _, it := range whole.Items {
				if want, ok := c.run[it.ID]; !ok || it.RunningBalanceMinor == nil || *it.RunningBalanceMinor != want {
					t.Errorf("%s: running of %s = %v, want %d (in account: %v)", c.name, it.ID, it.RunningBalanceMinor, want, ok)
				}
			}
			if c.f.Type == "" && len(whole.Items) != len(c.run) {
				t.Errorf("%s: %d items, oracle has %d", c.name, len(whole.Items), len(c.run))
			}
		}
		for _, size := range []int{1, 2, 3, 5, 7} {
			got := walk(t, svc, user, c.f, size)
			if len(got) != len(whole.Items) {
				t.Fatalf("%s size %d: %d items, want %d", c.name, size, len(got), len(whole.Items))
			}
			for i, it := range got {
				w := whole.Items[i]
				same := it.ID == w.ID && it.Type == w.Type && it.OccurredAt.Equal(w.OccurredAt) &&
					(it.ReversedAt == nil) == (w.ReversedAt == nil) && (it.RunningBalanceMinor == nil) == (w.RunningBalanceMinor == nil) &&
					(it.RunningBalanceMinor == nil || *it.RunningBalanceMinor == *w.RunningBalanceMinor) &&
					len(it.Postings) == len(w.Postings)
				if !same {
					t.Fatalf("%s size %d row %d: %+v, want %+v", c.name, size, i, it, w)
				}
			}
		}
	}
}

func withLimit(f ledger.HistoryFilter, n int) ledger.HistoryFilter {
	f.Limit = &n
	return f
}
