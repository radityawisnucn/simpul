package wealth_test

import (
	"errors"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

func TestValue(t *testing.T) {
	tests := []struct {
		name, qty, price, cur string
		want                  int64
	}{
		{"IDR whole", "100", "9250", "IDR", 925_000},
		{"IDR tie rounds to even down", "1", "0.5000", "IDR", 0},
		{"IDR tie rounds to even up", "3", "0.5000", "IDR", 2},
		{"USD cents", "0.5", "123.4567", "USD", 6_173}, // 61.72835 USD = 6172.835 cents
		{"USD exact", "10", "2.5", "USD", 2_500},
		{"fractional crypto", "0.00012345", "1000000000", "IDR", 123_450},
		{"zero price", "5", "0", "IDR", 0},
		{"stock in shares", "250", "4510", "IDR", 1_127_500},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			q, err := wealth.ParseQuantity(tt.qty)
			if err != nil {
				t.Fatal(err)
			}
			p, err := wealth.ParsePrice(tt.price)
			if err != nil {
				t.Fatal(err)
			}
			got, err := wealth.Value(q, p, tt.cur)
			if err != nil || got != tt.want {
				t.Errorf("Value = %d, %v; want %d", got, err, tt.want)
			}
		})
	}
}

func TestParseDecimalLimits(t *testing.T) {
	for _, s := range []string{"", "-1", "1e3", "1,5", ".5", "1.", "0x10", " 1", "1.123456789", "12345678901234567"} {
		if _, err := wealth.ParseQuantity(s); !errors.Is(err, wealth.ErrInvalidDecimal) {
			t.Errorf("ParseQuantity(%q) err = %v, want ErrInvalidDecimal", s, err)
		}
	}
	for _, s := range []string{"1.12345", "-0", "+1"} {
		if _, err := wealth.ParsePrice(s); !errors.Is(err, wealth.ErrInvalidDecimal) {
			t.Errorf("ParsePrice(%q) err = %v, want ErrInvalidDecimal", s, err)
		}
	}
}

func TestValueOverflow(t *testing.T) {
	q, _ := wealth.ParseQuantity("9999999999999999")
	p, _ := wealth.ParsePrice("9999999999999999")
	if _, err := wealth.Value(q, p, "IDR"); !errors.Is(err, wealth.ErrTooLarge) {
		t.Errorf("err = %v, want ErrTooLarge", err)
	}
}

func TestPnL(t *testing.T) {
	if p, pct := wealth.PnL(1_100, 1_000); p != 100 || pct != "10.0" {
		t.Errorf("gain = %d %q", p, pct)
	}
	if p, pct := wealth.PnL(900, 1_000); p != -100 || pct != "-10.0" {
		t.Errorf("loss = %d %q", p, pct)
	}
	if _, pct := wealth.PnL(1_123, 1_000); pct != "12.3" {
		t.Errorf("one decimal = %q", pct)
	}
	// 1/16 = 6.25 %: a tie at one decimal goes to the even 6.2; 3/16 = 18.75 % goes to the even 18.8.
	if _, pct := wealth.PnL(17, 16); pct != "6.2" {
		t.Errorf("6.25 -> %q, want 6.2", pct)
	}
	if _, pct := wealth.PnL(19, 16); pct != "18.8" {
		t.Errorf("18.75 -> %q, want 18.8", pct)
	}
	if _, pct := wealth.PnL(15, 16); pct != "-6.2" {
		t.Errorf("-6.25 -> %q, want -6.2", pct)
	}
	if _, pct := wealth.PnL(1_000, 1_000); pct != "0.0" {
		t.Errorf("flat -> %q, want 0.0", pct)
	}
	// A loss that rounds to zero is "0.0", never "-0.0".
	if _, pct := wealth.PnL(99_999, 100_000); pct != "0.0" {
		t.Errorf("tiny loss -> %q, want 0.0", pct)
	}
	// Cost zero has no percentage.
	if p, pct := wealth.PnL(500, 0); p != 500 || pct != "" {
		t.Errorf("zero cost = %d %q, want 500 and empty", p, pct)
	}
}

func TestShare(t *testing.T) {
	if got := wealth.Share(1, 3); got != "33.3" {
		t.Errorf("1/3 = %q", got)
	}
	if got := wealth.Share(0, 0); got != "0.0" {
		t.Errorf("0/0 = %q", got)
	}
	if got := wealth.Share(5, 5); got != "100.0" {
		t.Errorf("5/5 = %q", got)
	}
}
