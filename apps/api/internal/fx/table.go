package fx

import (
	"context"
	"fmt"
	"sort"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Table is every stored rate, read once, for a request that converts many journals (BR-35).
type Table struct {
	dates  []time.Time // ascending, 00:00 UTC
	text   []string
	parsed []Rate // filled on first use
}

func LoadTable(ctx context.Context, q *store.Queries) (*Table, error) {
	rows, err := q.ListFxRates(ctx, store.ListFxRatesParams{BaseCurrency: USD, QuoteCurrency: IDR})
	if err != nil {
		return nil, fmt.Errorf("fx: list rates: %w", err)
	}
	t := &Table{parsed: make([]Rate, len(rows))}
	for _, r := range rows {
		t.dates = append(t.dates, utcDay(r.RateDate.Time))
		t.text = append(t.text, r.Rate)
	}
	return t, nil
}

func (t *Table) at(i int) (Rate, error) {
	if t.parsed[i].r == nil {
		r, err := ParseRate(t.text[i])
		if err != nil {
			return Rate{}, fmt.Errorf("fx: stored rate: %w", err)
		}
		t.parsed[i] = r
	}
	return t.parsed[i], nil
}

// Empty is true when no rate is stored.
func (t *Table) Empty() bool { return len(t.dates) == 0 }

// Latest is the newest stored rate.
func (t *Table) Latest() (Rate, error) { return t.at(len(t.dates) - 1) }

// On is the rate of a local date (BR-35): the latest on or before it, else the oldest, with approximated set.
// Call it only on a table that is not Empty.
func (t *Table) On(date time.Time) (rate Rate, approximated bool, err error) {
	i := sort.Search(len(t.dates), func(i int) bool { return t.dates[i].After(utcDay(date)) }) - 1
	if i < 0 {
		i, approximated = 0, true
	}
	rate, err = t.at(i)
	return rate, approximated, err
}
