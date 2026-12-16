// Package budget holds the pure period and budget calculations (spec 10.2): no database, no clock.
// A calendar day is a time.Time at UTC midnight, as pgx reads a date column.
package budget

import "time"

const secondsPerDay = 24 * 60 * 60

// Window is a run of calendar days, both ends included.
type Window struct{ Start, End time.Time }

// Contains reports whether day lies in the window.
func (w Window) Contains(day time.Time) bool {
	return !day.Before(w.Start) && !day.After(w.End)
}

// LocalDate is the calendar day of an instant in the user's timezone (BR-20).
func LocalDate(at time.Time, loc *time.Location) time.Time {
	y, m, d := at.In(loc).Date()
	return date(y, m, d)
}

// Schedule is the user's pay cycle. Anchor is one payday; DAILY has none.
type Schedule struct {
	Frequency string // DAILY, WEEKLY, BIWEEKLY or MONTHLY
	Anchor    time.Time
}

// Period is the income period that contains day (BR-21).
func (s Schedule) Period(day time.Time) Window {
	switch s.Frequency {
	case "DAILY":
		return Window{Start: day, End: day}
	case "WEEKLY":
		start := day.AddDate(0, 0, -daysSinceWeekday(day, s.Anchor.Weekday()))
		return Window{Start: start, End: start.AddDate(0, 0, 6)}
	case "BIWEEKLY":
		// The extra +14 keeps the remainder positive for days before the anchor.
		start := day.AddDate(0, 0, -((daysBetween(s.Anchor, day)%14 + 14) % 14))
		return Window{Start: start, End: start.AddDate(0, 0, 13)}
	default: // MONTHLY
		y, m, _ := day.Date()
		start := payday(y, m, s.Anchor.Day())
		if day.Before(start) {
			m--
			start = payday(y, m, s.Anchor.Day())
		}
		return Window{Start: start, End: payday(y, m+1, s.Anchor.Day()).AddDate(0, 0, -1)}
	}
}

// LimitWindow is the window of a Budget limit (BR-23). A Budget without a limit (NONE) counts its
// spending over the income period.
func (s Schedule) LimitWindow(budgetPeriod string, day time.Time) Window {
	switch budgetPeriod {
	case "DAILY":
		return Window{Start: day, End: day}
	case "WEEKLY":
		start := day.AddDate(0, 0, -daysSinceWeekday(day, time.Monday))
		return Window{Start: start, End: start.AddDate(0, 0, 6)}
	case "MONTHLY":
		if s.Frequency != "MONTHLY" {
			y, m, _ := day.Date()
			return Window{Start: date(y, m, 1), End: date(y, m+1, 0)}
		}
	}
	return s.Period(day)
}

// RequiredPerPeriod is what to set aside each income period, this one included, to reach target by
// targetDate (BR-29). total is what was saved when the period started. A target date in the past
// leaves one period.
func (s Schedule) RequiredPerPeriod(total, target int64, targetDate, day time.Time) int64 {
	remaining := max(target-total, 0)
	from, to := s.Period(day).Start, s.Period(targetDate).Start
	var steps int
	switch s.Frequency {
	case "DAILY":
		steps = daysBetween(from, to)
	case "WEEKLY":
		steps = daysBetween(from, to) / 7
	case "BIWEEKLY":
		steps = daysBetween(from, to) / 14
	default: // MONTHLY: every calendar month holds exactly one period start
		steps = (to.Year()-from.Year())*12 + int(to.Month()) - int(from.Month())
	}
	n := int64(max(steps+1, 1))
	return (remaining + n - 1) / n
}

// SafeToSpendPerDay spreads pool over the days from day to periodEnd, both included (BR-46).
func SafeToSpendPerDay(pool int64, day, periodEnd time.Time) int64 {
	return max(pool, 0) / int64(daysBetween(day, periodEnd)+1)
}

func date(y int, m time.Month, d int) time.Time {
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

// payday is the anchor day in month m, or the last day of a shorter month. m may be out of range.
func payday(y int, m time.Month, anchorDay int) time.Time {
	last := date(y, m+1, 0)
	return date(last.Year(), last.Month(), min(anchorDay, last.Day()))
}

func daysSinceWeekday(day time.Time, weekday time.Weekday) int {
	return (int(day.Weekday()) - int(weekday) + 7) % 7
}

// daysBetween counts Unix seconds, because time.Sub saturates after 292 years.
func daysBetween(from, to time.Time) int {
	return int((to.Unix() - from.Unix()) / secondsPerDay)
}
