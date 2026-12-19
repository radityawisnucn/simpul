// Package fx holds the reference exchange rate: BR-28 conversion, the Frankfurter client and the job that stores
// one USD to IDR rate per day (FR-FX-01). Rates are exact decimals (math/big), never float64.
package fx

import (
	"errors"
	"fmt"
	"math/big"
	"regexp"
	"strings"
)

const (
	// USD and IDR are the one stored pair: how many IDR one USD buys (D-18).
	USD = "USD"
	IDR = "IDR"

	// sigDigits is BR-28's working precision; rateDecimals is the scale of fx_rates.rate.
	sigDigits    = 20
	rateDecimals = 10
)

var (
	ErrUnsupportedCurrency = errors.New("fx: only IDR and USD are supported")
	ErrSameCurrency        = errors.New("fx: both currencies are the same")
	ErrOverflow            = errors.New("fx: converted amount does not fit in int64")
	ErrInvalidRate         = errors.New("fx: rate is not a positive decimal")
)

var (
	decimalRe = regexp.MustCompile(`^[0-9]+(\.[0-9]+)?$`)
	ten       = big.NewInt(10)
	// maxRate is what numeric(20,10) can hold.
	maxRate = new(big.Rat).SetInt(new(big.Int).Exp(ten, big.NewInt(10), nil))
)

// Rate is the USD to IDR reference rate: a positive decimal with at most ten decimals.
// The zero value is invalid; build one with ParseRate or ImpliedRate.
type Rate struct{ r *big.Rat }

// ParseRate reads a plain decimal such as "16789.1234" and rounds it half-even to the ten decimals the
// column keeps. Signs, exponents, fractions and hex are refused.
func ParseRate(s string) (Rate, error) {
	if !decimalRe.MatchString(s) {
		return Rate{}, fmt.Errorf("%w: %q", ErrInvalidRate, s)
	}
	x, ok := new(big.Rat).SetString(s)
	if !ok {
		return Rate{}, fmt.Errorf("%w: %q", ErrInvalidRate, s)
	}
	return newRate(x)
}

func newRate(x *big.Rat) (Rate, error) {
	x = roundDecimals(x, rateDecimals)
	if x.Sign() <= 0 || x.Cmp(maxRate) >= 0 {
		return Rate{}, ErrInvalidRate
	}
	return Rate{r: x}, nil
}

// String is the canonical decimal without trailing zeros.
func (r Rate) String() string {
	if r.r == nil {
		return ""
	}
	s := r.r.FloatString(rateDecimals)
	if strings.Contains(s, ".") {
		s = strings.TrimRight(strings.TrimRight(s, "0"), ".")
	}
	return s
}

func exponent(cur string) (int, error) {
	switch cur {
	case "IDR":
		return 0, nil
	case "USD":
		return 2, nil
	}
	return 0, fmt.Errorf("%w: %q", ErrUnsupportedCurrency, cur)
}

// Convert is BR-28: round_half_even(from_minor × 10^(e_to − e_from) × r), with r for USD to IDR and 1/r for
// IDR to USD, both worked out to 20 significant digits before the last rounding. Same currency returns the amount.
func Convert(fromMinor int64, from, to string, rate Rate) (int64, error) {
	ef, err := exponent(from)
	if err != nil {
		return 0, err
	}
	et, err := exponent(to)
	if err != nil {
		return 0, err
	}
	if rate.r == nil || rate.r.Sign() <= 0 {
		return 0, ErrInvalidRate
	}
	if from == to {
		return fromMinor, nil
	}
	r := rate.r
	if from == IDR {
		r = roundSig(new(big.Rat).Inv(r), sigDigits)
	}
	x := new(big.Rat).SetInt64(fromMinor)
	x.Mul(x, pow10(et-ef))
	x.Mul(x, r)
	n := roundHalfEven(roundSig(x, sigDigits))
	if !n.IsInt64() {
		return 0, ErrOverflow
	}
	return n.Int64(), nil
}

// ImpliedRate is the USD to IDR rate behind one FX transfer: IDR minor × 100 / USD minor, rounded half-even to
// the ten decimals stored on the journal. Exactly one side must be USD and the other IDR.
func ImpliedRate(outMinor int64, outCur string, inMinor int64, inCur string) (Rate, error) {
	if outCur == inCur {
		if _, err := exponent(outCur); err != nil {
			return Rate{}, err
		}
		return Rate{}, ErrSameCurrency
	}
	for _, c := range []string{outCur, inCur} {
		if _, err := exponent(c); err != nil {
			return Rate{}, err
		}
	}
	if outMinor <= 0 || inMinor <= 0 {
		return Rate{}, ErrInvalidRate
	}
	usd, idr := outMinor, inMinor
	if outCur == IDR {
		usd, idr = inMinor, outMinor
	}
	x := new(big.Rat).SetFrac(new(big.Int).Mul(big.NewInt(idr), big.NewInt(100)), big.NewInt(usd))
	return newRate(x)
}

// Deviates is BR-33: |implied − reference| / reference > 5%, compared exactly.
func Deviates(implied, reference Rate) bool {
	d := new(big.Rat).Sub(implied.r, reference.r)
	d.Abs(d)
	d.Mul(d, big.NewRat(20, 1))
	return d.Cmp(reference.r) > 0
}

func pow10(n int) *big.Rat {
	p := new(big.Int).Exp(ten, big.NewInt(int64(abs(n))), nil)
	if n >= 0 {
		return new(big.Rat).SetInt(p)
	}
	return new(big.Rat).SetFrac(big.NewInt(1), p)
}

func abs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

// roundHalfEven rounds to the nearest integer, a tie going to the even one.
func roundHalfEven(x *big.Rat) *big.Int {
	num, den := new(big.Int).Abs(x.Num()), x.Denom()
	q, r := new(big.Int).QuoRem(num, den, new(big.Int))
	switch r.Lsh(r, 1).Cmp(den) {
	case 1:
		q.Add(q, big.NewInt(1))
	case 0:
		if q.Bit(0) == 1 {
			q.Add(q, big.NewInt(1))
		}
	}
	if x.Sign() < 0 {
		q.Neg(q)
	}
	return q
}

// roundDecimals rounds half-even to a fixed number of decimals.
func roundDecimals(x *big.Rat, decimals int) *big.Rat {
	scale := pow10(decimals)
	n := roundHalfEven(new(big.Rat).Mul(x, scale))
	return new(big.Rat).Quo(new(big.Rat).SetInt(n), scale)
}

// roundSig rounds half-even to the given number of significant digits.
func roundSig(x *big.Rat, digits int) *big.Rat {
	if x.Sign() == 0 {
		return new(big.Rat)
	}
	ax := new(big.Rat).Abs(x)
	// e is the exponent with 10^(e-1) <= |x| < 10^e; the length difference of num and den is within one of it.
	e := len(ax.Num().String()) - len(ax.Denom().String())
	for ax.Cmp(pow10(e)) >= 0 {
		e++
	}
	for ax.Cmp(pow10(e-1)) < 0 {
		e--
	}
	return roundDecimals(x, digits-e)
}

// RoundHalfEven is the integer nearest x, a tie going to the even one (BR-28, BR-30).
func RoundHalfEven(x *big.Rat) *big.Int { return roundHalfEven(x) }

// Exponent is the minor-unit exponent of a currency (BR-27).
func Exponent(cur string) (int, error) { return exponent(cur) }
