package fx_test

import (
	"context"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func TestTable_Lookup(t *testing.T) {
	ctx := context.Background()
	pool := testdb.New(t)
	q := store.New(pool)
	empty, err := fx.LoadTable(ctx, q)
	if err != nil || !empty.Empty() {
		t.Fatalf("empty table: %v %v", empty, err)
	}
	// Only the USD to IDR pair is read: another pair is ignored.
	for _, r := range []struct{ base, date, rate string }{
		{"USD", "2026-12-01", "16000"}, {"USD", "2026-12-03", "16500.25"}, {"EUR", "2026-11-01", "17000"},
	} {
		if _, err := pool.Exec(ctx, `INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ($1,'IDR',$2,$3::numeric,'test')`,
			r.base, r.date, r.rate); err != nil {
			t.Fatal(err)
		}
	}
	tab, err := fx.LoadTable(ctx, q)
	if err != nil || tab.Empty() {
		t.Fatalf("table: %v", err)
	}
	cases := []struct {
		name, date, want string
		approximated     bool
	}{
		{"exact date", "2026-12-03", "16500.25", false},
		{"nearest earlier", "2026-12-02", "16000", false},
		{"after the newest", "2027-01-15", "16500.25", false},
		{"only later dates", "2026-11-30", "16000", true},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			r, approximated, err := tab.On(day(c.date))
			if err != nil || r.String() != c.want || approximated != c.approximated {
				t.Errorf("On(%s) = %s %v %v, want %s %v", c.date, r, approximated, err, c.want, c.approximated)
			}
		})
	}
	// A second lookup of the same row answers from the parsed copy.
	if r, _, err := tab.On(day("2026-12-03")); err != nil || r.String() != "16500.25" {
		t.Errorf("repeat = %s %v", r, err)
	}
	if r, err := tab.Latest(); err != nil || r.String() != "16500.25" {
		t.Errorf("Latest = %s %v", r, err)
	}
}

func TestLoadTable_ClosedPoolFails(t *testing.T) {
	pool := testdb.New(t)
	q := store.New(pool)
	pool.Close()
	if _, err := fx.LoadTable(context.Background(), q); err == nil {
		t.Error("want an error from a closed pool")
	}
}
