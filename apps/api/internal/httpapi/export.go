package httpapi

import (
	"context"
	"net/http"

	"github.com/google/uuid"
)

// ExportService writes the user's data out as files (FR-SYS-08).
type ExportService interface {
	JournalsCSV(ctx context.Context, userID uuid.UUID) (name string, body []byte, err error)
}

// csvFile is written by hand: the generated 200 response cannot say `charset=utf-8`. The name is made by the
// service from a date, so it needs no escaping inside the quotes.
type csvFile struct {
	name string
	body []byte
}

func (f csvFile) VisitExportJournalsCsvResponse(w http.ResponseWriter) error {
	w.Header().Set("Content-Type", "text/csv; charset=utf-8")
	w.Header().Set("Content-Disposition", `attachment; filename="`+f.name+`"`)
	w.WriteHeader(http.StatusOK)
	_, err := w.Write(f.body)
	return err
}

func (s *server) ExportJournalsCsv(ctx context.Context, _ ExportJournalsCsvRequestObject) (ExportJournalsCsvResponseObject, error) {
	name, body, err := s.deps.Export.JournalsCSV(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	return csvFile{name: name, body: body}, nil
}
