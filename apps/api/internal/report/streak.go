package report

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Streak is BR-50. Days holds the counting days of the asked range; the counts cover the whole history.
type Streak struct {
	Today                   time.Time
	Current, Longest, Total int
	Days                    []time.Time
}

// streakOf reads ascending, distinct local dates. A run that reaches yesterday is still alive: today is not over.
func streakOf(days []time.Time, today time.Time) (current, longest int) {
	run := 0
	for i, d := range days {
		if i > 0 && days[i-1].AddDate(0, 0, 1).Equal(d) {
			run++
		} else {
			run = 1
		}
		longest = max(longest, run)
	}
	if n := len(days); n > 0 && !days[n-1].Before(today.AddDate(0, 0, -1)) {
		current = run
	}
	return current, longest
}

func (s *Service) Streak(ctx context.Context, userID uuid.UUID, from, to time.Time) (Streak, error) {
	if fields := checkRange(from, to); len(fields) > 0 {
		return Streak{}, &auth.ValidationError{Fields: fields}
	}
	var out Streak
	err := s.read(ctx, userID, "", func(q *store.Queries, cal calendar) error {
		rows, err := q.ListRecordedDays(ctx, store.ListRecordedDaysParams{UserID: userID, Timezone: cal.timezone})
		if err != nil {
			return fmt.Errorf("report: recorded days: %w", err)
		}
		all := make([]time.Time, len(rows))
		for i, r := range rows {
			all[i] = r.Time
			if !r.Time.Before(from) && !r.Time.After(to) {
				out.Days = append(out.Days, r.Time)
			}
		}
		out.Today, out.Total = cal.today, len(all)
		out.Current, out.Longest = streakOf(all, cal.today)
		return nil
	})
	return out, err
}
