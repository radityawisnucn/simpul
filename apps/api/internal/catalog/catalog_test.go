package catalog_test

import (
	"regexp"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
)

func TestKnown(t *testing.T) {
	if !catalog.Known("jago") {
		t.Error("jago should be known")
	}
	if catalog.Known("nope") || catalog.Known("") || catalog.Known("JAGO") {
		t.Error("unknown, empty and upper-case codes must not match")
	}

	codeRe := regexp.MustCompile(`^[a-z0-9]+$`)
	seen := map[string]bool{}
	for _, in := range catalog.Institutions() {
		if !codeRe.MatchString(in.Code) {
			t.Errorf("code %q is not lower-case [a-z0-9]+", in.Code)
		}
		if seen[in.Code] {
			t.Errorf("duplicate code %q", in.Code)
		}
		seen[in.Code] = true
		if in.Name == "" || (in.Type != "BANK" && in.Type != "EWALLET" && in.Type != "CASH") || (in.Currency != "IDR" && in.Currency != "USD") {
			t.Errorf("bad entry %+v", in)
		}
	}
}
