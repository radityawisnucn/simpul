// Package catalog is the institution list the mobile app offers in onboarding.
package catalog

import (
	_ "embed"
	"encoding/json"
)

// Institution is one bank, e-wallet, broker or cash entry. Type is BANK, EWALLET or CASH.
type Institution struct {
	Code     string `json:"code"`
	Name     string `json:"name"`
	Type     string `json:"type"`
	Currency string `json:"currency"`
	Budgeted bool   `json:"budgeted"`
}

//go:embed catalog.json
var raw []byte

var (
	list  = mustLoad()
	known = codes(list)
)

func mustLoad() []Institution {
	var l []Institution
	if err := json.Unmarshal(raw, &l); err != nil {
		panic("catalog: " + err.Error())
	}
	return l
}

func codes(l []Institution) map[string]bool {
	m := make(map[string]bool, len(l))
	for _, in := range l {
		m[in.Code] = true
	}
	return m
}

// Institutions returns a copy of the catalog in file order.
func Institutions() []Institution { return append([]Institution(nil), list...) }

// Known reports whether code is a catalog institution code (exact, lower-case).
func Known(code string) bool { return known[code] }

// Source serves the embedded catalog through the httpapi interface.
type Source struct{}

func (Source) Institutions() []Institution { return Institutions() }
