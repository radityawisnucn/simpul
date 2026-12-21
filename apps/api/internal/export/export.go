// Package export writes the user's own data out as files (FR-SYS-08). Nothing here writes to the database.
package export

import (
	"bytes"
	"context"
	"encoding/csv"
	"fmt"
	"strconv"
	"strings"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock}
}

var header = []string{
	"journal_id", "occurred_at", "type", "note", "category", "source", "fx_rate",
	"reversal_of", "amends_id", "reversed_at", "account", "budget", "amount_minor", "currency",
}

// Cell stops a spreadsheet from running a text cell as a formula: one that starts with = + - @, a tab or a
// carriage return gets a leading apostrophe. Amounts are numbers, not text cells, and are never passed here.
func Cell(s string) string {
	if s != "" && strings.ContainsRune("=+-@\t\r", rune(s[0])) {
		return "'" + s
	}
	return s
}

// JournalsCSV is the file name and the UTF-8 CSV of every posting of the user's journals, dates in the user's time
// zone. One read-only snapshot, so the rows agree with each other.
// shortcut: the file is built in memory; stream it when a user's history can reach hundreds of thousands of rows.
func (s *Service) JournalsCSV(ctx context.Context, userID uuid.UUID) (string, []byte, error) {
	tx, err := s.pool.BeginTx(ctx, pgx.TxOptions{IsoLevel: pgx.RepeatableRead, AccessMode: pgx.ReadOnly})
	if err != nil {
		return "", nil, fmt.Errorf("export: begin: %w", err)
	}
	defer func() { _ = tx.Rollback(context.WithoutCancel(ctx)) }()
	q := store.New(tx)
	u, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return "", nil, fmt.Errorf("export: get user: %w", err)
	}
	loc, err := time.LoadLocation(u.Timezone)
	if err != nil {
		return "", nil, fmt.Errorf("export: load timezone: %w", err)
	}
	rows, err := q.ListJournalExportRows(ctx, userID)
	if err != nil {
		return "", nil, fmt.Errorf("export: list: %w", err)
	}

	var buf bytes.Buffer
	w := csv.NewWriter(&buf)
	_ = w.Write(header)
	str := func(p *string) string {
		if p == nil {
			return ""
		}
		return Cell(*p)
	}
	id := func(p *uuid.UUID) string {
		if p == nil {
			return ""
		}
		return p.String()
	}
	for _, r := range rows {
		reversed := ""
		if r.ReversedAt != nil {
			reversed = r.ReversedAt.In(loc).Format(time.RFC3339)
		}
		_ = w.Write([]string{
			r.JournalID.String(), r.OccurredAt.In(loc).Format(time.RFC3339), r.Type, str(r.Note), str(r.Category), r.Source,
			r.FxRate, id(r.ReversalOf), id(r.AmendsID), reversed,
			Cell(r.AccountName), str(r.EnvelopeName), strconv.FormatInt(r.AmountMinor, 10), r.Currency,
		})
	}
	w.Flush()
	if err := w.Error(); err != nil {
		return "", nil, fmt.Errorf("export: write: %w", err)
	}
	return "simpul-journals-" + s.clock().In(loc).Format(time.DateOnly) + ".csv", buf.Bytes(), nil
}
