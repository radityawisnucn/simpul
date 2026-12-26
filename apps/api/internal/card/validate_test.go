package card_test

import (
	"errors"
	"strings"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
)

func fields(format, number string) card.Fields {
	return card.Fields{Name: "Alfamart", Number: number, Format: format, Color: card.DefaultColor, Category: card.DefaultCategory}
}

// code is "" when the fields are valid, else the single "field:code" expected.
func TestValidate_BR40(t *testing.T) {
	tests := []struct {
		name, format, number, want string
	}{
		{"ean13 valid", "EAN13", "4006381333931", ""},
		{"ean13 bad check digit", "EAN13", "4006381333932", "cardNumber:INVALID"},
		{"ean13 twelve digits", "EAN13", "400638133393", "cardNumber:INVALID"},
		{"ean13 fourteen digits", "EAN13", "40063813339310", "cardNumber:INVALID"},
		{"ean13 letter", "EAN13", "40063813339a1", "cardNumber:INVALID"},
		{"ean13 zero check digit", "EAN13", "4006381333900", ""},
		{"ean13 all zeros", "EAN13", "0000000000000", ""},
		{"code39 valid", "CODE39", "ABC-123 $/+%.", ""},
		{"code39 lowercase", "CODE39", "abc", "cardNumber:INVALID"},
		{"code39 underscore", "CODE39", "AB_C", "cardNumber:INVALID"},
		{"qr printable", "QR", "Hello 123~", ""},
		{"qr non ascii", "QR", "caf\u00e9", "cardNumber:INVALID"},
		{"qr control char", "QR", "ab\x7fcd", "cardNumber:INVALID"},
		{"qr 64 chars", "QR", strings.Repeat("a", 64), ""},
		{"qr 65 chars", "QR", strings.Repeat("a", 65), "cardNumber:TOO_LONG"},
		{"code128 printable", "CODE128", "A-1234 xyz", ""},
		{"code128 non ascii", "CODE128", "\u6f22", "cardNumber:INVALID"},
		{"trimmed", "QR", "  1234  ", ""},
		{"only spaces", "QR", "   ", "cardNumber:REQUIRED"},
		{"empty", "QR", "", "cardNumber:REQUIRED"},
		{"unknown format", "PDF417", "123", "codeFormat:INVALID"},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			f := fields(tc.format, tc.number)
			err := f.Validate()
			if tc.want == "" {
				if err != nil {
					t.Fatalf("want valid, got %v", err)
				}
				return
			}
			var ve *auth.ValidationError
			if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field+":"+ve.Fields[0].Code != tc.want {
				t.Fatalf("want %s, got %v", tc.want, err)
			}
		})
	}
}

func TestValidate_Trims(t *testing.T) {
	f := card.Fields{Name: "  Kopi  ", Number: " 1234 ", Format: "QR", Color: "#0050A0", Category: "FOOD", Note: ptr("  x  ")}
	if err := f.Validate(); err != nil {
		t.Fatal(err)
	}
	if f.Name != "Kopi" || f.Number != "1234" || *f.Note != "x" {
		t.Fatalf("not trimmed: %+v", f)
	}
}

func TestValidate_OtherFields(t *testing.T) {
	tests := []struct {
		name   string
		mutate func(*card.Fields)
		want   string
	}{
		{"name empty", func(f *card.Fields) { f.Name = " " }, "name:REQUIRED"},
		{"name 61 runes", func(f *card.Fields) { f.Name = strings.Repeat("\u00e9", 61) }, "name:TOO_LONG"},
		{"name 60 runes", func(f *card.Fields) { f.Name = strings.Repeat("\u00e9", 60) }, ""},
		{"color bad hex", func(f *card.Fields) { f.Color = "#GGGGGG" }, "color:INVALID"},
		{"color no hash", func(f *card.Fields) { f.Color = "0050A0" }, "color:INVALID"},
		{"note 141", func(f *card.Fields) { f.Note = ptr(strings.Repeat("n", 141)) }, "note:TOO_LONG"},
		{"note blank becomes nil", func(f *card.Fields) { f.Note = ptr("  ") }, ""},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			f := fields("QR", "123")
			tc.mutate(&f)
			err := f.Validate()
			if tc.want == "" {
				if err != nil {
					t.Fatalf("want valid, got %v", err)
				}
				if tc.name == "note blank becomes nil" && f.Note != nil {
					t.Fatalf("blank note must become nil, got %q", *f.Note)
				}
				return
			}
			var ve *auth.ValidationError
			if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field+":"+ve.Fields[0].Code != tc.want {
				t.Fatalf("want %s, got %v", tc.want, err)
			}
		})
	}
}

// A rejected number never shows up in the error text (spec 11: numbers are never logged).
func TestValidate_ErrorHasNoNumber(t *testing.T) {
	f := fields("EAN13", "9999999999999")
	err := f.Validate()
	if err == nil || strings.Contains(err.Error(), "9999999999999") {
		t.Fatalf("error leaks the number: %v", err)
	}
}

func ptr[T any](v T) *T { return &v }
