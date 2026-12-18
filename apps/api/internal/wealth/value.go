// Package wealth holds assets and debts, their valuation (BR-30) and the wealth summary (BR-32).
// Quantities and prices are exact decimals (math/big), never float64.
package wealth

import (
	"errors"
	"fmt"
	"math/big"
	"regexp"
	"strings"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

const (
	// maxIntDigits keeps quantity (numeric(24,8)) and price (numeric(20,4)) inside their columns.
	maxIntDigits  = 16
	quantityScale = 8
	priceScale    = 4
	rateScale     = 3
)

var (
	ErrInvalidDecimal = errors.New("wealth: not a plain decimal that fits the column")
	// ErrTooLarge means a value or cost passes the same ceiling as a ledger amount.
	ErrTooLarge = errors.New("wealth: value does not fit")
)

var decimalRe = regexp.MustCompile(`^[0-9]+(\.[0-9]+)?$`)

// Decimal is an exact non-negative decimal read from a string.
type Decimal struct {
	r     *big.Rat
	scale int
}

// ParseRate reads an interest rate in percent: up to 3 decimals, at most 100 (numeric(6,3)).
func ParseRate(s string) (Decimal, error) {
	d, err := parse(s, rateScale)
	if err == nil && d.r.Cmp(big.NewRat(100, 1)) > 0 {
		return Decimal{}, fmt.Errorf("%w: %q", ErrInvalidDecimal, s)
	}
	return d, err
}

// ParseQuantity reads up to 16 integer and 8 decimal digits.
func ParseQuantity(s string) (Decimal, error) { return parse(s, quantityScale) }

// ParsePrice reads up to 16 integer and 4 decimal digits.
func ParsePrice(s string) (Decimal, error) { return parse(s, priceScale) }

func parse(s string, scale int) (Decimal, error) {
	if !decimalRe.MatchString(s) {
		return Decimal{}, fmt.Errorf("%w: %q", ErrInvalidDecimal, s)
	}
	whole, frac, _ := strings.Cut(s, ".")
	if len(frac) > scale || len(strings.TrimLeft(whole, "0")) > maxIntDigits {
		return Decimal{}, fmt.Errorf("%w: %q", ErrInvalidDecimal, s)
	}
	r, ok := new(big.Rat).SetString(s)
	if !ok {
		return Decimal{}, fmt.Errorf("%w: %q", ErrInvalidDecimal, s)
	}
	return Decimal{r: r, scale: scale}, nil
}

// String is the canonical decimal without trailing zeros: "250", "4510.5".
func (d Decimal) String() string {
	s := d.r.FloatString(d.scale)
	if strings.Contains(s, ".") {
		s = strings.TrimRight(strings.TrimRight(s, "0"), ".")
	}
	return s
}

// IsZero reports a zero quantity or price.
func (d Decimal) IsZero() bool { return d.r.Sign() == 0 }

// IsOne reports exactly 1, the only quantity of a DEPOSIT or DEBT.
func (d Decimal) IsOne() bool { return d.r.Cmp(big.NewRat(1, 1)) == 0 }

// Value is BR-30: round_half_even(quantity × price × 10^e_quote) in the quote currency's minor units.
// The same call gives the cost when price is the average buy price.
func Value(quantity, price Decimal, quote string) (int64, error) {
	e, err := fx.Exponent(quote)
	if err != nil {
		return 0, err
	}
	x := new(big.Rat).Mul(quantity.r, price.r)
	x.Mul(x, new(big.Rat).SetInt(new(big.Int).Exp(big.NewInt(10), big.NewInt(int64(e)), nil)))
	n := fx.RoundHalfEven(x)
	if !n.IsInt64() || n.Int64() > ledger.MaxAmountMinor {
		return 0, ErrTooLarge
	}
	return n.Int64(), nil
}

// PnL is the unrealized profit value − cost and PnL % = PnL / cost with one decimal, half-even.
// The percentage is empty when cost is zero.
func PnL(value, cost int64) (int64, string) {
	pnl := value - cost
	if cost == 0 {
		return pnl, ""
	}
	return pnl, tenthsOfPercent(pnl, cost)
}

// Share is part / total as a percentage with one decimal; 0.0 when total is zero.
func Share(part, total int64) string {
	if total == 0 {
		return "0.0"
	}
	return tenthsOfPercent(part, total)
}

func tenthsOfPercent(num, den int64) string {
	x := new(big.Rat).SetFrac(new(big.Int).Mul(big.NewInt(num), big.NewInt(1000)), big.NewInt(den))
	n := fx.RoundHalfEven(x).Int64()
	sign := ""
	if n < 0 {
		sign, n = "-", -n
	}
	return fmt.Sprintf("%s%d.%d", sign, n/10, n%10)
}
