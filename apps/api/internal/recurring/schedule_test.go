package recurring_test

import (
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
)

func d(s string) time.Time {
	t, err := time.Parse("2006-01-02", s)
	if err != nil {
		panic(err)
	}
	return t
}

// BR-36: the n-th due date is the anchor plus n cycles, clamped each time from the anchor, so it never drifts.
func TestNextDue(t *testing.T) {
	cases := []struct {
		name    string
		anchor  string
		cycle   recurring.Cycle
		settled int
		want    string
	}{
		{"monthly 31 Jan to 28 Feb", "2027-01-31", recurring.Monthly, 1, "2027-02-28"},
		{"monthly 31 Jan to 31 Mar, no drift", "2027-01-31", recurring.Monthly, 2, "2027-03-31"},
		{"monthly leap year 29 Feb", "2028-01-31", recurring.Monthly, 1, "2028-02-29"},
		{"monthly 30 Apr after 31 Mar", "2027-01-31", recurring.Monthly, 3, "2027-04-30"},
		{"not settled yet", "2027-01-31", recurring.Monthly, 0, "2027-01-31"},
		{"weekly", "2026-12-18", recurring.Weekly, 3, "2027-01-08"},
		{"biweekly", "2026-12-18", recurring.Biweekly, 2, "2027-01-15"},
		{"quarterly clamps 31 Aug to 30 Nov", "2026-08-31", recurring.Quarterly, 1, "2026-11-30"},
		{"quarterly then 28 Feb", "2026-08-31", recurring.Quarterly, 2, "2027-02-28"},
		{"quarterly then 31 May", "2026-08-31", recurring.Quarterly, 3, "2027-05-31"},
		{"yearly 29 Feb to 28 Feb", "2028-02-29", recurring.Yearly, 1, "2029-02-28"},
		{"yearly back to 29 Feb", "2028-02-29", recurring.Yearly, 4, "2032-02-29"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			if got := recurring.NextDue(d(c.anchor), c.cycle, c.settled); !got.Equal(d(c.want)) {
				t.Errorf("NextDue = %s, want %s", got.Format(time.DateOnly), c.want)
			}
		})
	}
}

// BR-37: resuming (or re-anchoring) lands on the first occurrence on or after today.
func TestFirstOnOrAfter(t *testing.T) {
	cases := []struct {
		name, anchor string
		cycle        recurring.Cycle
		today, want  string
	}{
		{"anchor in the future", "2027-03-10", recurring.Monthly, "2026-12-18", "2027-03-10"},
		{"today is due", "2026-11-18", recurring.Monthly, "2026-12-18", "2026-12-18"},
		{"day after due", "2026-11-18", recurring.Monthly, "2026-12-19", "2027-01-18"},
		{"clamped anchor 31", "2026-01-31", recurring.Monthly, "2027-02-01", "2027-02-28"},
		{"clamped anchor 31 after Feb", "2026-01-31", recurring.Monthly, "2027-03-01", "2027-03-31"},
		{"weekly", "2026-12-01", recurring.Weekly, "2026-12-18", "2026-12-22"},
		{"weekly on the day", "2026-12-01", recurring.Weekly, "2026-12-22", "2026-12-22"},
		{"biweekly", "2026-12-01", recurring.Biweekly, "2026-12-16", "2026-12-29"},
		{"quarterly", "2026-01-15", recurring.Quarterly, "2026-12-18", "2027-01-15"},
		{"yearly leap anchor", "2024-02-29", recurring.Yearly, "2026-12-18", "2027-02-28"},
		{"yearly far back", "2000-02-29", recurring.Yearly, "2027-03-01", "2028-02-29"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			if got := recurring.FirstOnOrAfter(d(c.anchor), c.cycle, d(c.today)); !got.Equal(d(c.want)) {
				t.Errorf("FirstOnOrAfter = %s, want %s", got.Format(time.DateOnly), c.want)
			}
		})
	}
}

// Settling moves the due date to the occurrence after the current one, not to the one after today.
func TestAdvance(t *testing.T) {
	cases := []struct {
		anchor  string
		cycle   recurring.Cycle
		current string
		want    string
	}{
		{"2027-01-31", recurring.Monthly, "2027-01-31", "2027-02-28"},
		{"2027-01-31", recurring.Monthly, "2027-02-28", "2027-03-31"},
		{"2027-01-31", recurring.Monthly, "2027-03-31", "2027-04-30"},
		{"2026-12-01", recurring.Weekly, "2026-12-08", "2026-12-15"},
		{"2028-02-29", recurring.Yearly, "2029-02-28", "2030-02-28"},
	}
	for _, c := range cases {
		if got := recurring.Advance(d(c.anchor), c.cycle, d(c.current)); !got.Equal(d(c.want)) {
			t.Errorf("Advance(%s %s) = %s, want %s", c.anchor, c.current, got.Format(time.DateOnly), c.want)
		}
	}
}

// BR-31: a weekly bill inside a monthly period counts every occurrence, and an overdue one counts too.
func TestOccurrences(t *testing.T) {
	got := recurring.Occurrences(d("2026-12-01"), recurring.Weekly, d("2026-12-08"), d("2026-12-31"))
	want := []string{"2026-12-08", "2026-12-15", "2026-12-22", "2026-12-29"}
	if len(got) != len(want) {
		t.Fatalf("got %d occurrences %v, want %v", len(got), got, want)
	}
	for i, w := range want {
		if !got[i].Equal(d(w)) {
			t.Errorf("occurrence %d = %s, want %s", i, got[i].Format(time.DateOnly), w)
		}
	}
	if n := len(recurring.Occurrences(d("2026-12-01"), recurring.Monthly, d("2027-02-01"), d("2026-12-31"))); n != 0 {
		t.Errorf("next due after the window = %d occurrences, want 0", n)
	}
	m := recurring.Occurrences(d("2026-01-31"), recurring.Monthly, d("2026-12-31"), d("2027-03-31"))
	if len(m) != 4 || !m[2].Equal(d("2027-02-28")) || !m[3].Equal(d("2027-03-31")) {
		t.Errorf("monthly occurrences = %v", m)
	}
}

// BR-34: multiply before dividing, round down.
func TestMonthlyEquivalent(t *testing.T) {
	cases := []struct {
		amount int64
		cycle  recurring.Cycle
		want   int64
	}{
		{100_000, recurring.Monthly, 100_000},
		{100_000, recurring.Weekly, 433_333},   // 5,200,000 / 12
		{100_000, recurring.Biweekly, 216_666}, // 2,600,000 / 12
		{100_000, recurring.Quarterly, 33_333},
		{100_000, recurring.Yearly, 8_333},
		{999_999_999_999, recurring.Weekly, 4_333_333_333_329}, // 51,999,999,999,948 / 12, no overflow
		{1, recurring.Yearly, 0},
	}
	for _, c := range cases {
		if got := recurring.MonthlyEquivalent(c.amount, c.cycle); got != c.want {
			t.Errorf("MonthlyEquivalent(%d, %s) = %d, want %d", c.amount, c.cycle, got, c.want)
		}
	}
}

func TestCycleValid(t *testing.T) {
	for _, c := range []recurring.Cycle{"WEEKLY", "BIWEEKLY", "MONTHLY", "QUARTERLY", "YEARLY"} {
		if !c.Valid() {
			t.Errorf("%s should be valid", c)
		}
	}
	if recurring.Cycle("DAILY").Valid() {
		t.Error("DAILY is not a recurring cycle")
	}
}

// FirstOnOrAfter against stepping one occurrence at a time, for awkward anchors across leap years.
func TestFirstOnOrAfter_MatchesStepping(t *testing.T) {
	for _, a := range []string{"2024-02-29", "2026-01-31", "2026-08-31", "2026-12-18"} {
		anchor := d(a)
		for _, c := range []recurring.Cycle{recurring.Weekly, recurring.Biweekly, recurring.Monthly, recurring.Quarterly, recurring.Yearly} {
			for day := anchor.AddDate(0, 0, -40); day.Before(anchor.AddDate(5, 0, 0)); day = day.AddDate(0, 0, 3) {
				n := 0
				for recurring.NextDue(anchor, c, n).Before(day) {
					n++
				}
				if got, want := recurring.FirstOnOrAfter(anchor, c, day), recurring.NextDue(anchor, c, n); !got.Equal(want) {
					t.Fatalf("anchor %s %s day %s: got %s want %s", a, c, day.Format(time.DateOnly), got.Format(time.DateOnly), want.Format(time.DateOnly))
				}
			}
		}
	}
}
