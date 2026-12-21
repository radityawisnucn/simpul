package export_test

import (
	"context"
	"encoding/csv"
	"fmt"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/export"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// FR-SYS-08: a text cell that starts like a formula is prefixed so a spreadsheet shows it as text.
func TestCell(t *testing.T) {
	for in, want := range map[string]string{
		"=SUM(A1)":   "'=SUM(A1)",
		"+62812":     "'+62812",
		"-1":         "'-1",
		"@cmd":       "'@cmd",
		"\tx":        "'\tx",
		"\rx":        "'\rx",
		"Kopi":       "Kopi",
		"a=b":        "a=b",
		"":           "",
		"Rp 5.000-.": "Rp 5.000-.",
	} {
		if got := export.Cell(in); got != want {
			t.Errorf("Cell(%q) = %q, want %q", in, got, want)
		}
	}
}

func newUser(t *testing.T, pool *pgxpool.Pool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := pool.QueryRow(context.Background(), `INSERT INTO users
		(email, password_hash, display_name, is_onboarded, income_frequency, income_anchor, timezone)
		VALUES ($1, 'x', 'User', true, 'MONTHLY', '2026-12-25', 'Asia/Jakarta') RETURNING id`,
		fmt.Sprintf("u%s@example.com", uuid.NewString())).Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func parse(t *testing.T, b []byte) [][]string {
	t.Helper()
	rows, err := csv.NewReader(strings.NewReader(string(b))).ReadAll()
	if err != nil {
		t.Fatalf("not CSV: %v\n%s", err, b)
	}
	return rows
}

// The export holds one row per posting of the user's journals, reversals too, and nothing of anyone else.
func TestJournalsCSV(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	now := time.Date(2026, 12, 16, 10, 0, 0, 0, time.FixedZone("WIB", 7*3600))
	l := ledger.NewService(pool, func() time.Time { return now })
	uid, other := newUser(t, pool), newUser(t, pool)

	wallet := func(u uuid.UUID, name string) uuid.UUID {
		budgeted := true
		a, err := account.NewService(pool).Create(ctx, u, account.CreateInput{Name: name, Type: "BANK", InstitutionName: "BCA", Currency: "IDR", IsBudgeted: &budgeted})
		if err != nil {
			t.Fatal(err)
		}
		return a.ID
	}
	acc, otherAcc := wallet(uid, "Utama, \"BCA\""), wallet(other, "Lain")
	food, err := envelope.NewService(pool, func() time.Time { return now }).Create(ctx, uid, envelope.CreateInput{Name: "Makan", Kind: "NEEDS", Period: "NONE"})
	if err != nil {
		t.Fatal(err)
	}
	entry := func(u, a uuid.UUID, amount int64, when string, note *string, env *uuid.UUID) uuid.UUID {
		at, _ := time.Parse(time.RFC3339, when)
		in := ledger.EntryInput{AccountID: a, AmountMinor: amount, OccurredAt: at, Note: note, EnvelopeID: env}
		var r ledger.Result
		var err error
		if env == nil {
			r, err = l.Income(ctx, u, idempotency.Key{}, in)
		} else {
			r, err = l.Expense(ctx, u, idempotency.Key{}, in)
		}
		if err != nil {
			t.Fatal(err)
		}
		return r.Journal.ID
	}
	formula, coffee := "=HYPERLINK(\"http://x\")", "Kopi, enak"
	entry(uid, acc, 1_000_000, "2026-12-15T23:30:00Z", &formula, nil) // 06:30 on the 16th in Jakarta
	envs := envelope.NewService(pool, func() time.Time { return now })
	list, err := envs.List(ctx, uid, false)
	if err != nil || len(list.Items) == 0 {
		t.Fatalf("list Budgets: %v", err)
	}
	if _, err := l.EnvelopeTransfer(ctx, uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: acc, FromEnvelopeID: list.Items[0].ID, ToEnvelopeID: food.ID, AmountMinor: 500_000, OccurredAt: now,
	}); err != nil {
		t.Fatal(err)
	}
	spent := entry(uid, acc, 25_000, "2026-12-16T01:00:00Z", &coffee, &food.ID)
	if _, err := l.Reverse(ctx, uid, idempotency.Key{}, spent); err != nil {
		t.Fatal(err)
	}
	entry(other, otherAcc, 7_777, "2026-12-16T01:00:00Z", nil, nil)

	name, body, err := export.NewService(pool, func() time.Time { return now }).JournalsCSV(ctx, uid)
	if err != nil {
		t.Fatal(err)
	}
	if name != "simpul-journals-2026-12-16.csv" {
		t.Errorf("name = %q", name)
	}
	rows := parse(t, body)
	head := rows[0]
	col := map[string]int{}
	for i, h := range head {
		col[h] = i
	}
	for _, h := range []string{"journal_id", "occurred_at", "type", "note", "account", "budget", "amount_minor", "currency"} {
		if _, ok := col[h]; !ok {
			t.Fatalf("no column %q in %v", h, head)
		}
	}
	var amounts []string
	for _, r := range rows[1:] {
		amounts = append(amounts, r[col["amount_minor"]])
		if r[col["amount_minor"]] == "7777" {
			t.Errorf("another user's posting exported: %v", r)
		}
	}
	// Income, the Budget move, the expense and its reversal each leave their postings; the signs stay raw numbers.
	for _, want := range []string{"1000000", "-25000", "25000"} {
		found := false
		for _, a := range amounts {
			found = found || a == want
		}
		if !found {
			t.Errorf("amount %s missing from %v", want, amounts)
		}
	}
	var sawFormula, sawCoffee bool
	for _, r := range rows[1:] {
		switch r[col["note"]] {
		case "'" + formula:
			sawFormula = true
			if r[col["occurred_at"]] != "2026-12-16T06:30:00+07:00" {
				t.Errorf("occurred_at = %q, want the user's local time", r[col["occurred_at"]])
			}
			if r[col["account"]] != "Utama, \"BCA\"" {
				t.Errorf("account = %q", r[col["account"]])
			}
		case coffee:
			sawCoffee = true
		}
	}
	if !sawFormula || !sawCoffee {
		t.Errorf("formula note escaped = %v, comma note kept = %v\n%s", sawFormula, sawCoffee, body)
	}
}

func TestJournalsCSV_EmptyHasOnlyTheHeader(t *testing.T) {
	pool := testdb.New(t)
	_, body, err := export.NewService(pool, time.Now).JournalsCSV(context.Background(), newUser(t, pool))
	if err != nil {
		t.Fatal(err)
	}
	if rows := parse(t, body); len(rows) != 1 {
		t.Errorf("rows = %d, want only the header", len(rows))
	}
}
