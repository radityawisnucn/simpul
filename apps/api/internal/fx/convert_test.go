package fx

import (
	"errors"
	"math/big"
	"testing"
)

func mustRate(t *testing.T, s string) Rate {
	t.Helper()
	r, err := ParseRate(s)
	if err != nil {
		t.Fatalf("ParseRate(%q): %v", s, err)
	}
	return r
}

func TestConvert(t *testing.T) {
	tests := []struct {
		name     string
		minor    int64
		from, to string
		rate     string
		want     int64
	}{
		{"usd to idr exact", 1000, "USD", "IDR", "16000.5", 160_005},
		{"idr to usd exact", 160_005, "IDR", "USD", "16000.5", 1000},
		{"usd to idr tie goes to even down", 50, "USD", "IDR", "1", 0},
		{"usd to idr tie goes to even up", 150, "USD", "IDR", "1", 2},
		{"usd to idr tie 2.5 stays 2", 250, "USD", "IDR", "1", 2},
		{"idr to usd tie 0.5 stays 0", 1, "IDR", "USD", "200", 0},
		{"idr to usd tie 1.5 goes 2", 3, "IDR", "USD", "200", 2},
		{"idr to usd tie 2.5 stays 2", 5, "IDR", "USD", "200", 2},
		{"idr to usd uses 1/r", 1_600_000, "IDR", "USD", "16000", 10_000},
		{"same currency is unchanged", 12_345, "IDR", "IDR", "16000", 12_345},
		{"zero stays zero", 0, "USD", "IDR", "16000", 0},
		{"negative rounds half even symmetrically", -150, "USD", "IDR", "1", -2},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := Convert(tt.minor, tt.from, tt.to, mustRate(t, tt.rate))
			if err != nil || got != tt.want {
				t.Errorf("Convert = %d, %v; want %d", got, err, tt.want)
			}
		})
	}
}

func TestConvert_Errors(t *testing.T) {
	if _, err := Convert(1, "EUR", "IDR", mustRate(t, "1")); !errors.Is(err, ErrUnsupportedCurrency) {
		t.Errorf("EUR err = %v", err)
	}
	if _, err := Convert(1, "USD", "JPY", mustRate(t, "1")); !errors.Is(err, ErrUnsupportedCurrency) {
		t.Errorf("JPY err = %v", err)
	}
	if _, err := Convert(999_999_999_999, "USD", "IDR", mustRate(t, "9999999999")); !errors.Is(err, ErrOverflow) {
		t.Errorf("overflow err = %v", err)
	}
	if _, err := Convert(1, "USD", "IDR", Rate{}); err == nil {
		t.Error("zero rate: want an error")
	}
}

func TestRoundSig_TwentyDigits(t *testing.T) {
	third := big.NewRat(1, 3)
	if got := roundSig(third, 20).FloatString(25); got != "0.3333333333333333333300000" {
		t.Errorf("1/3 = %s", got)
	}
	twoThirds := big.NewRat(2, 3)
	if got := roundSig(twoThirds, 20).FloatString(25); got != "0.6666666666666666666700000" {
		t.Errorf("2/3 = %s", got)
	}
	big12 := new(big.Rat).SetFrac(big.NewInt(1_234_567_890_123), big.NewInt(1))
	if got := roundSig(big12, 20); got.Cmp(big12) != 0 {
		t.Errorf("a short number must not change: %s", got.FloatString(3))
	}
	if got := roundSig(new(big.Rat), 20); got.Sign() != 0 {
		t.Errorf("zero = %s", got)
	}
}

func TestParseRate(t *testing.T) {
	for in, want := range map[string]string{
		"16789.1234":         "16789.1234",
		"16789.10":           "16789.1",
		"16789":              "16789",
		"0.00006":            "0.00006",
		"16789.12345678905":  "16789.123456789", // ten decimals, half even: ...890|5 stays ...890
		"16789.12345678915":  "16789.1234567892",
		"9999999999.9999999": "9999999999.9999999",
	} {
		r, err := ParseRate(in)
		if err != nil {
			t.Errorf("ParseRate(%q): %v", in, err)
			continue
		}
		if r.String() != want {
			t.Errorf("ParseRate(%q).String() = %q, want %q", in, r.String(), want)
		}
	}
	for _, bad := range []string{"", " ", "abc", "-1", "0", "0.00000000001", "1e3", "1/3", "0x10", "1.2.3", "10000000000", "+5", "NaN"} {
		if _, err := ParseRate(bad); err == nil {
			t.Errorf("ParseRate(%q): want an error", bad)
		}
	}
}

func TestImpliedRate(t *testing.T) {
	r, err := ImpliedRate(10_000, "USD", 1_600_000, "IDR")
	if err != nil || r.String() != "16000" {
		t.Errorf("usd out = %s, %v", r, err)
	}
	// 20 USD (2000 cents) for 33,000 IDR: the same pair seen from the IDR side.
	r, err = ImpliedRate(33_000, "IDR", 2_000, "USD")
	if err != nil || r.String() != "1650" {
		t.Errorf("idr out = %s, %v", r, err)
	}
	// 1 IDR for 3 cents: 100 / 3 rounded to ten decimals.
	r, err = ImpliedRate(3, "USD", 1, "IDR")
	if err != nil || r.String() != "33.3333333333" {
		t.Errorf("rounding = %s, %v", r, err)
	}
	if _, err := ImpliedRate(1, "USD", 1, "USD"); !errors.Is(err, ErrSameCurrency) {
		t.Errorf("same currency err = %v", err)
	}
	if _, err := ImpliedRate(0, "USD", 1, "IDR"); err == nil {
		t.Error("zero amount: want an error")
	}
	if _, err := ImpliedRate(1, "EUR", 1, "IDR"); !errors.Is(err, ErrUnsupportedCurrency) {
		t.Errorf("EUR err = %v", err)
	}
}

func TestDeviates(t *testing.T) {
	ref := mustRate(t, "16000")
	for _, tt := range []struct {
		implied string
		want    bool
	}{
		{"16000", false},
		{"16800", false}, // exactly 5%
		{"16800.0000000001", true},
		{"15200", false}, // exactly -5%
		{"15199.9999999999", true},
		{"20000", true},
	} {
		if got := Deviates(mustRate(t, tt.implied), ref); got != tt.want {
			t.Errorf("Deviates(%s) = %v, want %v", tt.implied, got, tt.want)
		}
	}
}
