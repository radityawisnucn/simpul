// Package card stores member cards: the number is sealed with AES-256-GCM and only its last four
// characters stay readable in the database (FR-CRD-06). It never writes postings.
package card

import (
	"regexp"
	"strings"
	"unicode/utf8"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

const (
	FormatQR      = "QR"
	FormatCode128 = "CODE128"
	FormatEAN13   = "EAN13"
	FormatCode39  = "CODE39"

	DefaultFormat   = FormatQR
	DefaultColor    = "#14160F"
	DefaultCategory = "OTHER"

	maxNameLen   = 60
	maxNumberLen = 64
	maxNoteLen   = 140
)

var (
	colorRe  = regexp.MustCompile(`^#[0-9A-Fa-f]{6}$`)
	code39Re = regexp.MustCompile(`^[A-Z0-9 .$/+%-]+$`)
	ean13Re  = regexp.MustCompile(`^[0-9]{13}$`)
	// Printable ASCII, space included (BR-40 for QR and CODE128).
	asciiRe = regexp.MustCompile(`^[\x20-\x7e]+$`)
)

// Fields is the editable state of a card, checked as a whole on create and update.
type Fields struct {
	Name, Number, Format, Color string
	Category                    string
	Note                        *string
}

// Validate trims name, number and note (a blank note becomes nil) and applies BR-40 per format.
// The error names fields only, never the number.
func (f *Fields) Validate() error {
	var errs []auth.FieldError
	bad := func(field, code string) { errs = append(errs, auth.FieldError{Field: field, Code: code}) }

	f.Name = strings.TrimSpace(f.Name)
	switch n := utf8.RuneCountInString(f.Name); {
	case n == 0:
		bad("name", "REQUIRED")
	case n > maxNameLen:
		bad("name", "TOO_LONG")
	}

	formatOK := true
	switch f.Format {
	case FormatQR, FormatCode128, FormatEAN13, FormatCode39:
	default:
		formatOK = false
		bad("codeFormat", "INVALID")
	}

	f.Number = strings.TrimSpace(f.Number)
	switch n := utf8.RuneCountInString(f.Number); {
	case n == 0:
		bad("cardNumber", "REQUIRED")
	case n > maxNumberLen:
		bad("cardNumber", "TOO_LONG")
	case formatOK && !numberFits(f.Format, f.Number):
		bad("cardNumber", "INVALID")
	}

	if !colorRe.MatchString(f.Color) {
		bad("color", "INVALID")
	}

	switch f.Category {
	case "SHOPPING", "FOOD", "SPORT", "FUN", "TRAVEL", DefaultCategory:
	default:
		bad("category", "INVALID")
	}

	if f.Note != nil {
		note := strings.TrimSpace(*f.Note)
		switch {
		case note == "":
			f.Note = nil
		case utf8.RuneCountInString(note) > maxNoteLen:
			bad("note", "TOO_LONG")
		default:
			f.Note = &note
		}
	}

	if len(errs) > 0 {
		return &auth.ValidationError{Fields: errs}
	}
	return nil
}

func numberFits(format, n string) bool {
	switch format {
	case FormatEAN13:
		return ean13Re.MatchString(n) && ean13CheckOK(n)
	case FormatCode39:
		return code39Re.MatchString(n)
	default:
		return asciiRe.MatchString(n)
	}
}

// ean13CheckOK weights the first twelve digits 1, 3, 1, 3 and so on; the thirteenth makes the sum a multiple of ten.
func ean13CheckOK(n string) bool {
	sum := 0
	for i := range 12 {
		d := int(n[i] - '0')
		if i%2 == 1 {
			d *= 3
		}
		sum += d
	}
	return (10-sum%10)%10 == int(n[12]-'0')
}
