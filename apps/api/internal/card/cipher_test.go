package card_test

import (
	"bytes"
	"errors"
	"strings"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/card"
)

func key(b byte) []byte { return bytes.Repeat([]byte{b}, 32) }

func newCipher(t *testing.T) *card.Cipher {
	t.Helper()
	c, err := card.NewCipher(key(7))
	if err != nil {
		t.Fatal(err)
	}
	return c
}

func TestCipher_RoundTrip(t *testing.T) {
	c := newCipher(t)
	aad := []byte("row-1")
	blob, err := c.Seal("4006381333931", aad)
	if err != nil {
		t.Fatal(err)
	}
	got, err := c.Open(blob, aad)
	if err != nil || got != "4006381333931" {
		t.Fatalf("Open = %q, %v", got, err)
	}
}

func TestCipher_SealsDiffer(t *testing.T) {
	c := newCipher(t)
	a, _ := c.Seal("4006381333931", nil)
	b, _ := c.Seal("4006381333931", nil)
	if bytes.Equal(a, b) {
		t.Fatal("same blob twice: nonce is not random")
	}
	if bytes.Contains(a, []byte("4006381333931")) {
		t.Fatal("blob holds the plaintext")
	}
}

func TestCipher_RejectsTampering(t *testing.T) {
	c := newCipher(t)
	blob, _ := c.Seal("123", []byte("a"))
	flipped := bytes.Clone(blob)
	flipped[len(flipped)-1] ^= 1
	badVersion := bytes.Clone(blob)
	badVersion[0] = 9
	for name, tc := range map[string]struct {
		blob, aad []byte
	}{
		"other aad":   {blob, []byte("b")},
		"flipped bit": {flipped, []byte("a")},
		"bad version": {badVersion, []byte("a")},
		"too short":   {blob[:5], []byte("a")},
		"empty":       {nil, []byte("a")},
	} {
		if _, err := c.Open(tc.blob, tc.aad); !errors.Is(err, card.ErrDecrypt) {
			t.Errorf("%s: err = %v, want ErrDecrypt", name, err)
		}
	}
}

func TestCipher_OtherKeyCannotOpen(t *testing.T) {
	blob, _ := newCipher(t).Seal("123", nil)
	other, _ := card.NewCipher(key(8))
	if _, err := other.Open(blob, nil); !errors.Is(err, card.ErrDecrypt) {
		t.Fatalf("err = %v, want ErrDecrypt", err)
	}
}

func TestNewCipher_KeyLength(t *testing.T) {
	for _, n := range []int{0, 16, 31, 33} {
		_, err := card.NewCipher(bytes.Repeat([]byte("k"), n))
		if err == nil || strings.Contains(err.Error(), "kkkk") {
			t.Errorf("len %d: err = %v", n, err)
		}
	}
}
