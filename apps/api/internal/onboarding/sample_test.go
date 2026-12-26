package onboarding

import (
	"testing"
	"time"
)

// The plan must hold for whatever moment a demo starts: nothing ahead of now, no account, Budget or Free
// Funds below zero, and something recorded on each of the last days.
func TestSampleEvents_HoldForAnyDay(t *testing.T) {
	loc, err := time.LoadLocation("Asia/Jakarta")
	if err != nil {
		t.Fatal(err)
	}
	limits := map[string]int64{}
	for _, b := range sampleBudgets {
		limits[b.ref] = b.limit
	}
	first := time.Date(2027, 12, 1, 0, 0, 30, 0, loc)
	for n := range 2 * 400 {
		now := first.Add(time.Duration(n) * 11 * time.Hour)
		events := sampleEvents(now)
		if len(events) < 130 || len(events) > 250 {
			t.Fatalf("%s: %d journals", now, len(events))
		}
		type cell struct{ account, envelope string }
		balance, cells := map[string]int64{}, map[cell]int64{}
		days := map[string]bool{}
		move := func(e sampleEvent, account, envelope string, amount int64) {
			balance[account] += amount
			cells[cell{account, envelope}] += amount
			if balance[account] < 0 || cells[cell{account, envelope}] < 0 {
				t.Fatalf("%s: %s %q at %s takes %s/%s below zero", now, e.kind, e.note, e.at, account, envelope)
			}
		}
		for i, e := range events {
			if e.at.After(now) || (i > 0 && e.at.Before(events[i-1].at)) {
				t.Fatalf("%s: %s %q at %s is out of order or ahead", now, e.kind, e.note, e.at)
			}
			switch e.kind {
			case "OPENING", "INCOME":
				move(e, e.account, "", e.amount)
			case "EXPENSE":
				move(e, e.account, e.envelope, -e.amount)
			case "TRANSFER":
				move(e, e.account, "", -e.amount)
				move(e, e.to, "", e.amount)
			case "ALLOCATION":
				if len(e.lines) == 0 {
					t.Fatalf("%s: empty allocation", now)
				}
				for _, l := range e.lines {
					move(e, e.account, "", -l.amount)
					move(e, e.account, l.envelope, l.amount)
					if limit := limits[l.envelope]; limit > 0 && cells[cell{e.account, l.envelope}] != limit {
						t.Fatalf("%s: %s holds %d after the top-up, limit %d", now, l.envelope, cells[cell{e.account, l.envelope}], limit)
					}
				}
			}
			if e.kind != "OPENING" && e.kind != "ALLOCATION" {
				days[e.at.Format(time.DateOnly)] = true
			}
		}
		// Right after midnight today can still be empty; the streak then runs to yesterday.
		for back := 1; back < sampleStreak; back++ {
			if day := now.AddDate(0, 0, -back).Format(time.DateOnly); !days[day] {
				t.Fatalf("%s: nothing recorded on %s", now, day)
			}
		}
	}
}
