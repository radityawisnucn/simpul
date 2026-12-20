// Package recurring holds recurring items (bills and expected income): the pure schedule functions of
// BR-34, BR-36 and BR-37 and the service that edits, lists and settles them. A calendar day is a time.Time
// at UTC midnight, as pgx reads a date column.
package recurring

import "time"

type Cycle string

const (
	Weekly    Cycle = "WEEKLY"
	Biweekly  Cycle = "BIWEEKLY"
	Monthly   Cycle = "MONTHLY"
	Quarterly Cycle = "QUARTERLY"
	Yearly    Cycle = "YEARLY"
)

func (c Cycle) Valid() bool {
	switch c {
	case Weekly, Biweekly, Monthly, Quarterly, Yearly:
		return true
	}
	return false
}

// maxOccurrences caps Occurrences. An anchor is at most 366 days back at create (53 weekly occurrences), so it
// is reached only by an item left unsettled for about 19 years; D-86 accepts the silent cut there.
const maxOccurrences = 1000

// NextDue is the n-th due date: the anchor advanced by n cycles (BR-36). Monthly cycles clamp to the last day
// of a shorter month from the anchor every time, so 31 Jan gives 28 Feb and then 31 Mar.
func NextDue(anchor time.Time, c Cycle, n int) time.Time {
	switch c {
	case Weekly:
		return anchor.AddDate(0, 0, 7*n)
	case Biweekly:
		return anchor.AddDate(0, 0, 14*n)
	}
	return addMonths(anchor, n*monthsPerCycle(c))
}

// FirstOnOrAfter is the first due date on or after day (BR-37).
func FirstOnOrAfter(anchor time.Time, c Cycle, day time.Time) time.Time {
	return NextDue(anchor, c, indexOnOrAfter(anchor, c, day))
}

// Advance is the due date after current, which must itself be a due date of the schedule.
func Advance(anchor time.Time, c Cycle, current time.Time) time.Time {
	return NextDue(anchor, c, indexOnOrAfter(anchor, c, current)+1)
}

// Occurrences lists the due dates from `from` through `until`, both included. `from` is the stored next due
// date, so an overdue item lists the occurrences it still owes (BR-31).
func Occurrences(anchor time.Time, c Cycle, from, until time.Time) []time.Time {
	var out []time.Time
	for n := indexOnOrAfter(anchor, c, from); len(out) < maxOccurrences; n++ {
		due := NextDue(anchor, c, n)
		if due.After(until) {
			break
		}
		out = append(out, due)
	}
	return out
}

// MonthlyEquivalent is BR-34 in the item's own currency, rounded down. Amounts stop at 999,999,999,999, so
// multiplying by 52 first stays far inside int64.
func MonthlyEquivalent(amount int64, c Cycle) int64 {
	switch c {
	case Weekly:
		return amount * 52 / 12
	case Biweekly:
		return amount * 26 / 12
	}
	return amount / int64(monthsPerCycle(c))
}

func monthsPerCycle(c Cycle) int {
	switch c {
	case Quarterly:
		return 3
	case Yearly:
		return 12
	}
	return 1
}

// indexOnOrAfter is the smallest n whose due date is on or after day.
func indexOnOrAfter(anchor time.Time, c Cycle, day time.Time) int {
	if !day.After(anchor) {
		return 0
	}
	var n int
	switch c {
	case Weekly:
		return ceilDiv(int(day.Sub(anchor).Hours()/24), 7)
	case Biweekly:
		return ceilDiv(int(day.Sub(anchor).Hours()/24), 14)
	default:
		months := (day.Year()-anchor.Year())*12 + int(day.Month()-anchor.Month())
		// Two cycles short of the estimate is always before day, so the loop only walks forward.
		n = max(months/monthsPerCycle(c)-2, 0)
	}
	for NextDue(anchor, c, n).Before(day) {
		n++
	}
	return n
}

func ceilDiv(a, b int) int { return (a + b - 1) / b }

func addMonths(anchor time.Time, months int) time.Time {
	y, m, _ := anchor.Date()
	last := time.Date(y, m+time.Month(months)+1, 0, 0, 0, 0, 0, time.UTC)
	return time.Date(last.Year(), last.Month(), min(anchor.Day(), last.Day()), 0, 0, 0, 0, time.UTC)
}
