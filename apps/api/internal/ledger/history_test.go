package ledger_test

import (
	"context"
	"encoding/base64"
	"errors"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func history(t *testing.T, svc *ledger.Service, user uuid.UUID, f ledger.HistoryFilter) ledger.HistoryPage {
	t.Helper()
	p, err := svc.List(context.Background(), user, f)
	if err != nil {
		t.Fatalf("list %+v: %v", f, err)
	}
	return p
}

func ids(p ledger.HistoryPage) []uuid.UUID {
	out := []uuid.UUID{}
	for _, it := range p.Items {
		out = append(out, it.ID)
	}
	return out
}

// runnings is the running balance of each item, newest first.
func runnings(t *testing.T, p ledger.HistoryPage) []int64 {
	t.Helper()
	out := []int64{}
	for _, it := range p.Items {
		if it.RunningBalanceMinor == nil {
			t.Fatalf("no running balance on %+v", it)
		}
		out = append(out, *it.RunningBalanceMinor)
	}
	return out
}

func expenseAt(t *testing.T, svc *ledger.Service, user, acc uuid.UUID, amount int64, at time.Time) uuid.UUID {
	t.Helper()
	in := entry(acc, amount)
	in.OccurredAt = at
	res, err := svc.Expense(context.Background(), user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	return res.Journal.ID
}

// walk reads the history page by page.
func walk(t *testing.T, svc *ledger.Service, user uuid.UUID, f ledger.HistoryFilter, limit int) []ledger.HistoryItem {
	t.Helper()
	f.Limit = &limit
	got := []ledger.HistoryItem{}
	for range 100 {
		p := history(t, svc, user, f)
		if len(p.Items) == 0 || len(p.Items) > limit {
			t.Fatalf("limit %d: page of %d", limit, len(p.Items))
		}
		got = append(got, p.Items...)
		if p.NextCursor == nil {
			return got
		}
		f.Cursor = *p.NextCursor
	}
	t.Fatalf("limit %d: the cursor does not end", limit)
	return nil
}

// rawJournal writes a journal with one Free Funds posting and a chosen created_at; the service takes now().
func rawJournal(t *testing.T, pool *pgxpool.Pool, user, acc uuid.UUID, typ string, amount int64, at, created time.Time, reversalOf *uuid.UUID) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `WITH j AS (
		INSERT INTO journal_entries (user_id, type, occurred_at, created_at, reversal_of) VALUES ($1, $2, $3, $4, $5)
		RETURNING id, user_id, occurred_at)
		INSERT INTO postings (journal_id, user_id, account_id, envelope_id, amount_minor, currency, occurred_at)
		SELECT id, user_id, $6, (SELECT e.id FROM envelopes e WHERE e.user_id = j.user_id AND e.is_system), $7, 'IDR', occurred_at FROM j
		RETURNING journal_id`, user, typ, at, created, reversalOf, acc, amount)
}

// BR-45: at one instant the latest recorded comes first, and the cursor walks it without gaps or repeats.
func TestList_OrderAndCursorWithTies(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)

	older := incomeAt(t, svc, user, acc, 1, now.Add(-time.Hour))
	tied := []uuid.UUID{}
	for range 4 {
		tied = append(tied, incomeAt(t, svc, user, acc, 1, now.Add(-time.Minute)))
	}
	newest := incomeAt(t, svc, user, acc, 1, now)
	slices.Reverse(tied)
	want := append(append([]uuid.UUID{newest}, tied...), older)

	all := history(t, svc, user, ledger.HistoryFilter{})
	if !slices.Equal(ids(all), want) || all.NextCursor != nil {
		t.Fatalf("all = %v next %v, want %v", ids(all), all.NextCursor, want)
	}
	if all.Items[0].Type != "INCOME" || len(all.Items[0].Postings) != 1 || all.Items[0].RunningBalanceMinor != nil {
		t.Errorf("item = %+v", all.Items[0])
	}

	for _, limit := range []int{1, 2, 3, 4} {
		if got := ids(ledger.HistoryPage{Items: walk(t, svc, user, ledger.HistoryFilter{}, limit)}); !slices.Equal(got, want) {
			t.Errorf("limit %d: got %v, want %v", limit, got, want)
		}
	}
}

// BR-45: a void shares its original's occurred_at and must follow it, or the running balance shows a
// value the account never had.
func TestList_VoidFollowsItsOriginal(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	incomeAt(t, svc, user, acc, 1_000, now.Add(-time.Hour))
	want := []uuid.UUID{}
	for range 4 {
		spent := expenseAt(t, svc, user, acc, 100, now)
		res, err := svc.Reverse(context.Background(), user, noKey, spent)
		if err != nil {
			t.Fatal(err)
		}
		want = append([]uuid.UUID{res.Journal.ID, spent}, want...)
	}

	got := history(t, svc, user, ledger.HistoryFilter{AccountID: &acc})
	if !slices.Equal(ids(got)[:len(want)], want) {
		t.Errorf("order = %v, want %v", ids(got)[:len(want)], want)
	}
	if r := runnings(t, got); !slices.Equal(r, []int64{1_000, 900, 1_000, 900, 1_000, 900, 1_000, 900, 1_000}) {
		t.Errorf("running = %v", r)
	}
}

// An amend that keeps occurredAt is the latest recording at that instant.
func TestList_AmendAtTheSameInstant(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	opening := incomeAt(t, svc, user, acc, 1_000, now.Add(-time.Hour))
	first := expenseAt(t, svc, user, acc, 100, now)
	b, c, d := expenseAt(t, svc, user, acc, 10, now), expenseAt(t, svc, user, acc, 20, now), expenseAt(t, svc, user, acc, 30, now)
	res, err := svc.Amend(context.Background(), user, noKey, first, ledger.AmendInput{AccountID: &acc, AmountMinor: 200, OccurredAt: now})
	if err != nil {
		t.Fatal(err)
	}

	got := history(t, svc, user, ledger.HistoryFilter{AccountID: &acc})
	want := []uuid.UUID{res.Journal.ID, d, c, b, opening}
	if !slices.Equal(ids(got), want) || !slices.Equal(runnings(t, got), []int64{740, 940, 970, 990, 1_000}) {
		t.Errorf("got %v %v, want %v", ids(got), runnings(t, got), want)
	}
}

// With occurred_at and created_at both equal, reversals come first in time (so last in the list), then
// id decides. One item per page crosses every kind of tie.
func TestList_CursorAcrossFullTies(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	at, created := now.Add(-time.Minute), now

	originals, plain, reversals := []uuid.UUID{}, []uuid.UUID{}, []uuid.UUID{}
	for i := range 3 {
		old := now.Add(-time.Hour)
		originals = append(originals, rawJournal(t, pool, user, acc, "INCOME", 100, old, old.Add(time.Duration(i)*time.Second), nil))
	}
	for _, o := range originals {
		plain = append(plain, rawJournal(t, pool, user, acc, "INCOME", 10, at, created, nil))
		reversals = append(reversals, rawJournal(t, pool, user, acc, "REVERSAL", -100, at, created, &o))
	}
	byIDDesc := func(a, b uuid.UUID) int { return slices.Compare(b[:], a[:]) }
	slices.SortFunc(plain, byIDDesc)
	slices.SortFunc(reversals, byIDDesc)
	slices.Reverse(originals)
	want := slices.Concat(plain, reversals, originals)
	balances := []int64{30, 20, 10, 0, 100, 200, 300, 200, 100}

	got := walk(t, svc, user, ledger.HistoryFilter{AccountID: &acc}, 1)
	if !slices.Equal(ids(ledger.HistoryPage{Items: got}), want) || !slices.Equal(runnings(t, ledger.HistoryPage{Items: got}), balances) {
		t.Errorf("got %v %v, want %v %v", ids(ledger.HistoryPage{Items: got}), runnings(t, ledger.HistoryPage{Items: got}), want, balances)
	}
}

func TestList_DefaultLimitIs20(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	for range 21 {
		incomeAt(t, svc, user, acc, 1, now)
	}
	if p := history(t, svc, user, ledger.HistoryFilter{}); len(p.Items) != 20 || p.NextCursor == nil {
		t.Errorf("page of %d, next %v", len(p.Items), p.NextCursor)
	}
}

// The running balance is chronological over the whole account: filters and pages do not change it.
func TestList_RunningBalance(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc, other := newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	incomeAt(t, svc, user, acc, 1_000, now.Add(-3*time.Hour))
	expenseAt(t, svc, user, acc, 300, now.Add(-time.Hour))
	incomeAt(t, svc, user, other, 9_999, now.Add(-time.Hour))
	incomeAt(t, svc, user, acc, 50, now.Add(-2*time.Hour)) // backdated: recorded last

	f := ledger.HistoryFilter{AccountID: &acc}
	if got := runnings(t, history(t, svc, user, f)); !slices.Equal(got, []int64{750, 1_050, 1_000}) {
		t.Errorf("running = %v", got)
	}
	f.Type = "INCOME"
	if got := runnings(t, history(t, svc, user, f)); !slices.Equal(got, []int64{1_050, 1_000}) {
		t.Errorf("incomes only = %v", got)
	}
	one := 1
	f = ledger.HistoryFilter{AccountID: &acc, Limit: &one}
	first := history(t, svc, user, f)
	f.Cursor = *first.NextCursor
	if got := runnings(t, history(t, svc, user, f)); !slices.Equal(got, []int64{1_050}) {
		t.Errorf("second page = %v", got)
	}
}

// A Wallet's history covers its Pockets, so the newest running balance is the Wallet balance (BR-48).
func TestList_WalletIncludesPockets(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	wallet := newAccount(t, pool, user, true)
	before := incomeAt(t, svc, user, wallet, 500, now.Add(-3*time.Hour))
	a, b := newPocket(t, pool, user, wallet), newPocket(t, pool, user, wallet)
	inA := incomeAt(t, svc, user, a, 1_000, now.Add(-2*time.Hour))
	move, err := svc.AccountTransfer(ctx, user, noKey, ledger.AccountTransferInput{
		FromAccountID: a, ToAccountID: b, AmountMinor: 400, OccurredAt: now.Add(-time.Hour),
	})
	if err != nil {
		t.Fatal(err)
	}

	got := history(t, svc, user, ledger.HistoryFilter{AccountID: &wallet})
	if !slices.Equal(ids(got), []uuid.UUID{move.Journal.ID, inA, before}) || !slices.Equal(runnings(t, got), []int64{1_500, 1_500, 500}) {
		t.Errorf("wallet: %v %v", ids(got), runnings(t, got))
	}
	pocket := history(t, svc, user, ledger.HistoryFilter{AccountID: &b})
	if !slices.Equal(ids(pocket), []uuid.UUID{move.Journal.ID}) || !slices.Equal(runnings(t, pocket), []int64{400}) {
		t.Errorf("pocket: %v %v", ids(pocket), runnings(t, pocket))
	}
}

// FR-TXN-04: envelope, type, date range in the user's timezone and text in the note.
func TestList_Filters(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false) // timezone Asia/Jakarta (UTC+7)
	acc, second := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	food := newEnvelope(t, pool, user)

	// 16:59:59Z is 23:59:59 on 10 December in Jakarta, 17:00Z is already 11 December.
	day10 := incomeAt(t, svc, user, acc, 10_000, time.Date(2026, 12, 10, 16, 59, 59, 0, time.UTC))
	in := withEnvelope(entry(acc, 100), food)
	in.OccurredAt = time.Date(2026, 12, 10, 17, 0, 0, 0, time.UTC)
	note := "Kopi 50% susu"
	in.Note = &note
	spent, err := svc.Expense(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	day11 := spent.Journal.ID
	other := incomeAt(t, svc, user, second, 70, time.Date(2026, 12, 12, 3, 0, 0, 0, time.UTC))

	d := func(day int) *time.Time {
		v := time.Date(2026, 12, day, 0, 0, 0, 0, time.UTC)
		return &v
	}
	ff := freeFunds(t, pool, user)
	tests := []struct {
		name string
		f    ledger.HistoryFilter
		want []uuid.UUID
	}{
		{"account", ledger.HistoryFilter{AccountID: &second}, []uuid.UUID{other}},
		{"envelope", ledger.HistoryFilter{EnvelopeID: &food}, []uuid.UUID{day11}},
		{"free funds", ledger.HistoryFilter{EnvelopeID: &ff}, []uuid.UUID{other, day10}},
		{"account and envelope on one posting", ledger.HistoryFilter{AccountID: &second, EnvelopeID: &food}, []uuid.UUID{}},
		{"type", ledger.HistoryFilter{Type: "EXPENSE"}, []uuid.UUID{day11}},
		{"from", ledger.HistoryFilter{From: d(11)}, []uuid.UUID{other, day11}},
		{"to", ledger.HistoryFilter{To: d(10)}, []uuid.UUID{day10}},
		{"one day", ledger.HistoryFilter{From: d(11), To: d(11)}, []uuid.UUID{day11}},
		{"note, any case", ledger.HistoryFilter{Search: " kOPI "}, []uuid.UUID{day11}},
		{"percent is text", ledger.HistoryFilter{Search: "0%"}, []uuid.UUID{day11}},
		{"underscore is text", ledger.HistoryFilter{Search: "_"}, []uuid.UUID{}},
		{"blank search", ledger.HistoryFilter{Search: "  "}, []uuid.UUID{other, day11, day10}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := ids(history(t, svc, user, tt.f)); !slices.Equal(got, tt.want) {
				t.Errorf("got %v, want %v", got, tt.want)
			}
		})
	}
}

// ADR-0048: the search reads the place of a journal and its category too, and never another user's.
func TestList_SearchBeyondTheNote(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	exec := func(sql string, args ...any) {
		t.Helper()
		if _, err := pool.Exec(ctx, sql, args...); err != nil {
			t.Fatal(err)
		}
	}
	user := newUser(t, pool, false)
	jago, cash := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	daily := newPocket(t, pool, user, jago)
	food := newEnvelope(t, pool, user)
	exec(`UPDATE accounts SET name = 'Utama', institution_name = 'Jago' WHERE id = $1`, jago)
	exec(`UPDATE accounts SET name = 'Harian', institution_name = 'Jago' WHERE id = $1`, daily)
	exec(`UPDATE accounts SET name = 'Dompet', institution_name = 'Tunai' WHERE id = $1`, cash)
	exec(`UPDATE envelopes SET name = 'Makan' WHERE id = $1`, food)

	pay := incomeAt(t, svc, user, daily, 10_000, now.Add(-4*time.Hour))
	in := withEnvelope(entry(daily, 100), food)
	in.OccurredAt = now.Add(-3 * time.Hour)
	res, err := svc.Expense(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	lunch := res.Journal.ID
	coins := incomeAt(t, svc, user, cash, 70, now.Add(-2*time.Hour))
	exec(`UPDATE journal_entries SET category_id = (SELECT id FROM categories WHERE code = 'food_drinks') WHERE id = $1`, lunch)
	exec(`UPDATE journal_entries SET category_id = (SELECT id FROM categories WHERE code = 'salary') WHERE id = $1`, pay)

	stranger := newUser(t, pool, false)
	theirs := newAccount(t, pool, stranger, true)
	exec(`UPDATE accounts SET institution_name = 'Jago' WHERE id = $1`, theirs)
	incomeAt(t, svc, stranger, theirs, 5, now.Add(-time.Hour))

	for _, tt := range []struct {
		name string
		f    ledger.HistoryFilter
		want []uuid.UUID
	}{
		{"institution", ledger.HistoryFilter{Search: "jago"}, []uuid.UUID{lunch, pay}},
		{"wallet of a pocket", ledger.HistoryFilter{Search: "utama"}, []uuid.UUID{lunch, pay}},
		{"pocket", ledger.HistoryFilter{Search: "HARIAN"}, []uuid.UUID{lunch, pay}},
		{"budget", ledger.HistoryFilter{Search: "makan"}, []uuid.UUID{lunch}},
		{"pocket and budget as the row reads", ledger.HistoryFilter{Search: "harian makan"}, []uuid.UUID{lunch}},
		{"another wallet", ledger.HistoryFilter{Search: "tunai"}, []uuid.UUID{coins}},
		{"the system envelope has no name of its own", ledger.HistoryFilter{Search: "free funds"}, []uuid.UUID{}},
		{"category by code", ledger.HistoryFilter{Search: "gaji", SearchCategories: []string{"salary"}}, []uuid.UUID{pay}},
		{"category or place", ledger.HistoryFilter{Search: "makan", SearchCategories: []string{"salary"}}, []uuid.UUID{lunch, pay}},
		{"categories without a search do nothing", ledger.HistoryFilter{SearchCategories: []string{"salary"}}, []uuid.UUID{coins, lunch, pay}},
		{"with another filter", ledger.HistoryFilter{Search: "jago", Type: "EXPENSE"}, []uuid.UUID{lunch}},
	} {
		t.Run(tt.name, func(t *testing.T) {
			if got := ids(history(t, svc, user, tt.f)); !slices.Equal(got, tt.want) {
				t.Errorf("got %v, want %v", got, tt.want)
			}
		})
	}

	// A void is found under the category of what it voids.
	void, err := svc.Reverse(ctx, user, noKey, lunch)
	if err != nil {
		t.Fatal(err)
	}
	got := ids(history(t, svc, user, ledger.HistoryFilter{Search: "restoran", SearchCategories: []string{"food_drinks"}}))
	if !slices.Equal(got, []uuid.UUID{void.Journal.ID, lunch}) {
		t.Errorf("void: got %v", got)
	}
}

// BR-07: only the newest journal of an amend chain is listed, labelled with the original amount.
// A void is not folded: the journal and its REVERSAL both stay.
func TestList_FoldsAmendChains(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	opening := incomeAt(t, svc, user, acc, 1_000, now.Add(-2*time.Hour))
	first := expenseAt(t, svc, user, acc, 100, now.Add(-time.Hour))

	amend := func(id uuid.UUID, amount int64) uuid.UUID {
		t.Helper()
		res, err := svc.Amend(ctx, user, noKey, id, ledger.AmendInput{AccountID: &acc, AmountMinor: amount, OccurredAt: now.Add(-time.Hour)})
		if err != nil {
			t.Fatal(err)
		}
		return res.Journal.ID
	}
	newest := amend(amend(first, 200), 300)

	got := history(t, svc, user, ledger.HistoryFilter{AccountID: &acc})
	if !slices.Equal(ids(got), []uuid.UUID{newest, opening}) || !slices.Equal(runnings(t, got), []int64{700, 1_000}) {
		t.Fatalf("got %v %v", ids(got), runnings(t, got))
	}
	head := got.Items[0]
	if head.OriginalAmountMinor == nil || *head.OriginalAmountMinor != 100 || head.OriginalCurrency == nil || *head.OriginalCurrency != "IDR" {
		t.Errorf("original amount = %v %v", head.OriginalAmountMinor, head.OriginalCurrency)
	}
	if got.Items[1].OriginalAmountMinor != nil || got.Items[1].OriginalCurrency != nil {
		t.Errorf("an unamended journal has no original amount: %+v", got.Items[1])
	}
	if all := history(t, svc, user, ledger.HistoryFilter{}); !slices.Equal(ids(all), []uuid.UUID{newest, opening}) {
		t.Errorf("unfiltered = %v", ids(all))
	}
	if revs := history(t, svc, user, ledger.HistoryFilter{Type: "REVERSAL"}); len(revs.Items) != 0 {
		t.Errorf("amend reversals are hidden: %v", ids(revs))
	}

	voided, err := svc.Reverse(ctx, user, noKey, newest)
	if err != nil {
		t.Fatal(err)
	}
	after := history(t, svc, user, ledger.HistoryFilter{AccountID: &acc})
	if len(after.Items) != 3 {
		t.Fatalf("after void = %v", ids(after))
	}
	byID := map[uuid.UUID]ledger.HistoryItem{}
	for _, it := range after.Items {
		byID[it.ID] = it
	}
	if byID[newest].ReversedAt == nil || byID[voided.Journal.ID].ReversalOf == nil || *byID[voided.Journal.ID].ReversalOf != newest {
		t.Errorf("void pair = %+v", after.Items)
	}
	if after.Items[2].ID != opening {
		t.Errorf("oldest = %v", after.Items[2].ID)
	}
}

func TestList_OnlyTheUsersData(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	mine, theirs := newAccount(t, pool, user, true), newAccount(t, pool, other, true)
	theirBudget := newEnvelope(t, pool, other)
	a := incomeAt(t, svc, user, mine, 1, now)
	incomeAt(t, svc, other, theirs, 2, now)
	incomeAt(t, svc, other, theirs, 3, now.Add(-time.Hour))

	if got := ids(history(t, svc, user, ledger.HistoryFilter{})); !slices.Equal(got, []uuid.UUID{a}) {
		t.Errorf("got %v", got)
	}
	one := 1
	cursor := history(t, svc, other, ledger.HistoryFilter{Limit: &one}).NextCursor
	for _, id := range ids(history(t, svc, user, ledger.HistoryFilter{Cursor: *cursor})) {
		if id != a {
			t.Errorf("another user's cursor leaked %v", id)
		}
	}
	unknown := uuid.New()
	for name, f := range map[string]ledger.HistoryFilter{
		"foreign account": {AccountID: &theirs}, "unknown account": {AccountID: &unknown},
		"foreign envelope": {EnvelopeID: &theirBudget}, "unknown envelope": {EnvelopeID: &unknown},
	} {
		if _, err := svc.List(ctx, user, f); !errors.Is(err, ledger.ErrNotFound) {
			t.Errorf("%s: err = %v, want ErrNotFound", name, err)
		}
	}
}

func TestList_Validation(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	zero, big := 0, 101
	later, earlier := now, now.AddDate(0, 0, -1)
	b64 := func(s string) string { return base64.RawURLEncoding.EncodeToString([]byte(s)) }

	tests := []struct {
		name, field string
		f           ledger.HistoryFilter
	}{
		{"limit zero", "limit", ledger.HistoryFilter{Limit: &zero}},
		{"limit above 100", "limit", ledger.HistoryFilter{Limit: &big}},
		{"unknown type", "type", ledger.HistoryFilter{Type: "GIFT"}},
		{"to before from", "to", ledger.HistoryFilter{From: &later, To: &earlier}},
		{"NUL in search", "q", ledger.HistoryFilter{Search: "a\x00"}},
		{"invalid UTF-8 in search", "q", ledger.HistoryFilter{Search: "\xff"}},
		{"search longer than a note", "q", ledger.HistoryFilter{Search: strings.Repeat("é", 141)}},
		{"cursor longer than any cursor", "cursor", ledger.HistoryFilter{Cursor: strings.Repeat("A", 257)}},
		{"cursor not base64", "cursor", ledger.HistoryFilter{Cursor: "***"}},
		{"cursor too short", "cursor", ledger.HistoryFilter{Cursor: b64("2026-12-10T10:00:00Z " + uuid.NewString())}},
		{"cursor without a time", "cursor", ledger.HistoryFilter{Cursor: b64("x 2026-12-10T10:00:00Z true " + uuid.NewString())}},
		{"cursor without a recording time", "cursor", ledger.HistoryFilter{Cursor: b64("2026-12-10T10:00:00Z x true " + uuid.NewString())}},
		{"cursor without a rank", "cursor", ledger.HistoryFilter{Cursor: b64("2026-12-10T10:00:00Z 2026-12-10T10:00:00Z x " + uuid.NewString())}},
		{"cursor without an id", "cursor", ledger.HistoryFilter{Cursor: b64("2026-12-10T10:00:00Z 2026-12-10T10:00:00Z true x")}},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := svc.List(context.Background(), user, tt.f)
			var ve *auth.ValidationError
			if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field != tt.field {
				t.Errorf("err = %v %+v, want field %s", err, ve, tt.field)
			}
		})
	}
}

// The caps sit exactly at the longest valid input: a note holds 140 characters, a cursor about 150.
func TestList_LengthCapsAllowTheLongestValidInput(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	incomeAt(t, svc, user, acc, 1, now)
	one := 1
	incomeAt(t, svc, user, acc, 1, now.Add(-time.Hour))
	if _, err := svc.List(context.Background(), user, ledger.HistoryFilter{Search: strings.Repeat("é", 140)}); err != nil {
		t.Errorf("140-character search: %v", err)
	}
	first := history(t, svc, user, ledger.HistoryFilter{Limit: &one})
	if first.NextCursor == nil || len(*first.NextCursor) > 256 {
		t.Fatalf("cursor = %v", first.NextCursor)
	}
	if _, err := svc.List(context.Background(), user, ledger.HistoryFilter{Cursor: *first.NextCursor}); err != nil {
		t.Errorf("real cursor: %v", err)
	}
}
