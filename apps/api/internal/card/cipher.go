package card

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/rand"
	"errors"
	"fmt"
)

const (
	keyLen = 32
	// blobVersion leads every sealed number so a later key or format change can tell old rows apart.
	blobVersion = 1
)

// ErrDecrypt hides which check failed (version, length, tag) from the caller.
var ErrDecrypt = errors.New("card: cannot decrypt card number")

// Cipher seals card numbers with AES-256-GCM (FR-CRD-06). The key comes from CARD_ENC_KEY only.
type Cipher struct{ gcm cipher.AEAD }

func NewCipher(key []byte) (*Cipher, error) {
	if len(key) != keyLen {
		return nil, fmt.Errorf("card: encryption key must be %d bytes, got %d", keyLen, len(key))
	}
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, fmt.Errorf("card: cipher: %w", err)
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, fmt.Errorf("card: cipher: %w", err)
	}
	return &Cipher{gcm: gcm}, nil
}

// Seal returns version || nonce || ciphertext+tag. aad is authenticated but not stored: pass the
// row identity so a blob copied to another row fails to open.
func (c *Cipher) Seal(plain string, aad []byte) ([]byte, error) {
	nonce := make([]byte, c.gcm.NonceSize())
	if _, err := rand.Read(nonce); err != nil {
		return nil, fmt.Errorf("card: nonce: %w", err)
	}
	out := append([]byte{blobVersion}, nonce...)
	return c.gcm.Seal(out, nonce, []byte(plain), aad), nil
}

func (c *Cipher) Open(blob, aad []byte) (string, error) {
	n := c.gcm.NonceSize()
	if len(blob) < 1+n || blob[0] != blobVersion {
		return "", ErrDecrypt
	}
	plain, err := c.gcm.Open(nil, blob[1:1+n], blob[1+n:], aad)
	if err != nil {
		return "", ErrDecrypt
	}
	return string(plain), nil
}
