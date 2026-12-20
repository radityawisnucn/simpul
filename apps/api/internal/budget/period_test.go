package budget_test

import (
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
)

func day(s string) time.Time {
	d, err := time.Parse("2006-01-02", s)
	if err != nil {
		panic(err)
	}
	return d
}

func window(start, end string) budget.Window {
	return budget.Window{Start: day(start), End: day(end)}
}

func wantWindow(t *testing.T, got, want budget.Window) {
	t.Helper()
	if !got.Start.Equal(want.Start) || !got.End.Equal(want.End) {
		t.Errorf("window = %s..%s, want %s..%s", got.Start.Format("2006-01-02"), got.End.Format("2006-01-02"),
			want.Start.Format("2006-01-02"), want.End.Format("2006-01-02"))
	}
}

// BR-20: the calendar day is the one in the user's timezone.
func TestLocalDate(t *testing.T) {
	tests := []struct {
		name, at, zone, want string
	}{
		{"after midnight in Makassar", "2026-12-16T16:10:00Z", "Asia/Makassar", "2026-12-17"},
		{"same instant still the 16th in Jakarta", "2026-12-16T16:10:00Z", "Asia/Jakarta", "2026-12-16"},
		{"exactly local midnight", "2026-12-16T16:00:00Z", "Asia/Makassar", "2026-12-17"},
		{"one second before local midnight", "2026-12-16T15:59:59Z", "Asia/Makassar", "2026-12-16"},
		{"new year ahead of UTC", "2026-12-31T17:00:00Z", "Asia/Jakarta", "2027-01-01"},
		{"new year behind UTC", "2027-01-01T02:00:00Z", "America/New_York", "2026-12-31"},
		{"leap day", "2028-02-28T17:00:00Z", "Asia/Jakarta", "2028-02-29"},
		{"day clocks jump forward", "2027-03-14T07:30:00Z", "America/New_York", "2027-03-14"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			at, err := time.Parse(time.RFC3339, tt.at)
			if err != nil {
				t.Fatal(err)
			}
			loc, err := time.LoadLocation(tt.zone)
			if err != nil {
				t.Fatal(err)
			}
			if got := budget.LocalDate(at, loc); !got.Equal(day(tt.want)) {
				t.Errorf("LocalDate(%s, %s) = %s, want %s", tt.at, tt.zone, got, tt.want)
			}
		})
	}
}

// TC-API-026 and TC-API-027 (BR-21).
func TestSchedule_Period(t *testing.T) {
	tests := []struct {
		name, frequency, anchor, day, start, end string
	}{
		{"daily", "DAILY", "", "2026-12-16", "2026-12-16", "2026-12-16"},

		// 2026-12-25 is a Friday.
		{"weekly mid week", "WEEKLY", "2026-12-25", "2026-12-16", "2026-12-11", "2026-12-17"},
		{"weekly on the anchor weekday", "WEEKLY", "2026-12-25", "2026-12-18", "2026-12-18", "2026-12-24"},
		{"weekly day before the anchor weekday", "WEEKLY", "2026-12-25", "2026-12-17", "2026-12-11", "2026-12-17"},
		{"weekly across the year", "WEEKLY", "2026-12-25", "2026-12-31", "2026-12-25", "2026-12-31"},

		{"biweekly on the anchor", "BIWEEKLY", "2026-12-25", "2026-12-25", "2026-12-25", "2027-01-07"},
		{"biweekly day before the anchor", "BIWEEKLY", "2026-12-25", "2026-12-24", "2026-12-11", "2026-12-24"},
		{"biweekly next cycle", "BIWEEKLY", "2026-12-25", "2027-01-08", "2027-01-08", "2027-01-21"},
		{"biweekly first day of an earlier cycle", "BIWEEKLY", "2026-12-25", "2026-12-11", "2026-12-11", "2026-12-24"},
		{"biweekly two cycles back", "BIWEEKLY", "2026-12-25", "2026-12-10", "2026-11-27", "2026-12-10"},

		{"monthly before payday", "MONTHLY", "2026-12-25", "2026-12-03", "2026-11-25", "2026-12-24"},
		{"monthly on payday, December to January", "MONTHLY", "2026-12-25", "2026-12-25", "2026-12-25", "2027-01-24"},
		{"monthly anchor 1", "MONTHLY", "2026-12-01", "2027-01-01", "2027-01-01", "2027-01-31"},
		{"anchor 31 before the February clamp", "MONTHLY", "2026-12-31", "2027-02-27", "2027-01-31", "2027-02-27"},
		{"anchor 31 on the February clamp", "MONTHLY", "2026-12-31", "2027-02-28", "2027-02-28", "2027-03-30"},
		{"anchor 31 goes back to 31 after February", "MONTHLY", "2026-12-31", "2027-03-31", "2027-03-31", "2027-04-29"},
		{"anchor 31 in a 30 day month", "MONTHLY", "2026-12-31", "2027-04-30", "2027-04-30", "2027-05-30"},
		{"anchor 31 before the leap day", "MONTHLY", "2026-12-31", "2028-02-28", "2028-01-31", "2028-02-28"},
		{"anchor 31 on the leap day", "MONTHLY", "2026-12-31", "2028-02-29", "2028-02-29", "2028-03-30"},
		{"anchor 29 in a common February", "MONTHLY", "2026-12-29", "2027-02-28", "2027-02-28", "2027-03-28"},
		{"leap day anchor", "MONTHLY", "2028-02-29", "2028-03-29", "2028-03-29", "2028-04-28"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			s := budget.Schedule{Frequency: tt.frequency}
			if tt.anchor != "" {
				s.Anchor = day(tt.anchor)
			}
			wantWindow(t, s.Period(day(tt.day)), window(tt.start, tt.end))
		})
	}
}

// BR-23.
func TestSchedule_LimitWindow(t *testing.T) {
	monthly := budget.Schedule{Frequency: "MONTHLY", Anchor: day("2026-12-25")}
	weekly := budget.Schedule{Frequency: "WEEKLY", Anchor: day("2026-12-25")}
	tests := []struct {
		name       string
		schedule   budget.Schedule
		limit, day string
		start, end string
	}{
		{"daily", monthly, "DAILY", "2026-12-16", "2026-12-16", "2026-12-16"},
		{"weekly starts Monday", weekly, "WEEKLY", "2026-12-16", "2026-12-14", "2026-12-20"},
		{"weekly on Sunday", weekly, "WEEKLY", "2026-12-20", "2026-12-14", "2026-12-20"},
		{"weekly on Monday", weekly, "WEEKLY", "2026-12-21", "2026-12-21", "2026-12-27"},
		{"weekly across the year", weekly, "WEEKLY", "2027-01-01", "2026-12-28", "2027-01-03"},
		{"monthly follows the pay cycle", monthly, "MONTHLY", "2026-12-16", "2026-11-25", "2026-12-24"},
		{"monthly is the calendar month otherwise", weekly, "MONTHLY", "2028-02-10", "2028-02-01", "2028-02-29"},
		{"no limit follows the income period", weekly, "NONE", "2026-12-16", "2026-12-11", "2026-12-17"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			wantWindow(t, tt.schedule.LimitWindow(tt.limit, day(tt.day)), window(tt.start, tt.end))
		})
	}
}

func TestWindow_Contains(t *testing.T) {
	w := window("2026-12-14", "2026-12-20")
	for d, want := range map[string]bool{"2026-12-13": false, "2026-12-14": true, "2026-12-20": true, "2026-12-21": false} {
		if got := w.Contains(day(d)); got != want {
			t.Errorf("Contains(%s) = %v, want %v", d, got, want)
		}
	}
}

// TC-API-030 (BR-29).
func TestSchedule_RequiredPerPeriod(t *testing.T) {
	const wednesday = "2026-12-16"
	tests := []struct {
		name, frequency string
		total, target   int64
		targetDate      string
		want            int64
	}{
		// Periods 11-25, 12-25 and 01-25: three, and the division rounds up.
		{"three periods left", "MONTHLY", 0, 1_000_000, "2027-02-01", 333_334},
		{"part of it saved", "MONTHLY", 400_000, 1_000_000, "2027-02-01", 200_000},
		{"target date in the current period", "MONTHLY", 0, 1_000_000, "2026-12-24", 1_000_000},
		{"target date on the next payday", "MONTHLY", 0, 1_000_000, "2026-12-25", 500_000},
		{"a year ahead", "MONTHLY", 0, 13_000_000, "2027-12-01", 1_000_000},
		{"target date passed", "MONTHLY", 0, 1_000_000, "2025-01-01", 1_000_000},
		{"target reached", "MONTHLY", 1_200_000, 1_000_000, "2027-02-01", 0},
		{"overspent envelope owes more", "MONTHLY", -100_000, 1_000_000, "2026-12-20", 1_100_000},
		{"daily counts today", "DAILY", 0, 900, "2026-12-18", 300},
		{"weekly", "WEEKLY", 0, 900, "2026-12-18", 450},
		{"biweekly", "BIWEEKLY", 0, 900, "2027-01-08", 300},
		{"far target date", "DAILY", 0, 999_999_999_999, "9999-12-31", 343_396},
		{"target date today", "MONTHLY", 0, 700, "2026-12-16", 700},
		{"target date the day before this period", "MONTHLY", 0, 700, "2026-11-24", 700},
		{"one short of the target", "MONTHLY", 999_999, 1_000_000, "2027-02-01", 1},
		{"exactly at the target", "MONTHLY", 1_000_000, 1_000_000, "2027-02-01", 0},
		{"largest target over two periods", "MONTHLY", 0, 999_999_999_999, "2026-12-25", 500_000_000_000},
		{"largest target in one period", "MONTHLY", 0, 999_999_999_999, "2026-12-20", 999_999_999_999},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			s := budget.Schedule{Frequency: tt.frequency, Anchor: day("2026-12-25")}
			got := s.RequiredPerPeriod(tt.total, tt.target, day(tt.targetDate), day(wednesday))
			if got != tt.want {
				t.Errorf("RequiredPerPeriod = %d, want %d", got, tt.want)
			}
		})
	}
}

// BR-29 with an anchor on the 31st: short months start on their last day and still hold one period start.
func TestSchedule_RequiredPerPeriod_ShortMonths(t *testing.T) {
	s := budget.Schedule{Frequency: "MONTHLY", Anchor: day("2026-12-31")}
	today := day("2027-02-10") // inside the period that started 2027-01-31
	for _, tt := range []struct {
		name, targetDate string
		want             int64
	}{
		{"target on the short month's payday", "2027-02-28", 450},
		{"target in the clamped month", "2027-03-05", 450},
		{"target on the next 31st", "2027-03-31", 300},
	} {
		t.Run(tt.name, func(t *testing.T) {
			if got := s.RequiredPerPeriod(0, 900, day(tt.targetDate), today); got != tt.want {
				t.Errorf("RequiredPerPeriod = %d, want %d", got, tt.want)
			}
		})
	}
}

// BR-46.
func TestSafeToSpendPerDay(t *testing.T) {
	tests := []struct {
		name     string
		pool     int64
		day, end string
		want     int64
	}{
		{"rounds down over the days left, today included", 1_000_000, "2026-12-16", "2026-12-24", 111_111},
		{"last day of the period", 50_000, "2026-12-24", "2026-12-24", 50_000},
		{"nothing when the pool is negative", -5_000, "2026-12-16", "2026-12-24", 0},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := budget.SafeToSpendPerDay(tt.pool, day(tt.day), day(tt.end)); got != tt.want {
				t.Errorf("SafeToSpendPerDay = %d, want %d", got, tt.want)
			}
		})
	}
}
