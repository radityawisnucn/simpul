package recurring

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// DueBy adds up the occurrences of the active items on active budgeted accounts that are overdue or fall on or
// before until: every occurrence counts, so a weekly bill inside a monthly period counts four or five times
// (BR-31, BR-46); an overdue INCOME is skipped. Items in another currency cannot sit on a budgeted account, so nothing is converted.
func DueBy(ctx context.Context, q *store.Queries, userID uuid.UUID, today, until time.Time) (incomeMinor, billsMinor int64, err error) {
	rows, err := q.ListProjectedRecurringItems(ctx, userID)
	if err != nil {
		return 0, 0, fmt.Errorf("recurring: list projected: %w", err)
	}
	for _, r := range rows {
		from := r.NextDueDate.Time
		if r.Kind == "INCOME" && from.Before(today) {
			from = FirstOnOrAfter(r.AnchorDate.Time, Cycle(r.Cycle), today) // income not received yet is no money (BR-31)
		}
		n := int64(len(Occurrences(r.AnchorDate.Time, Cycle(r.Cycle), from, until)))
		if r.Kind == "INCOME" {
			incomeMinor += n * r.AmountMinor
		} else {
			billsMinor += n * r.AmountMinor
		}
	}
	return incomeMinor, billsMinor, nil
}
