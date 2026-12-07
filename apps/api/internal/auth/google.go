package auth

import (
	"context"
	"slices"
	"strings"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
)

type GoogleIdentity struct {
	Sub, Email, Name string
	IssuedAt         time.Time
}

type GoogleVerifier interface {
	Verify(ctx context.Context, idToken string) (GoogleIdentity, error)
}

type googleVerifier struct {
	clientIDs []string
	verifier  *oidc.IDTokenVerifier
}

// Google signs ID tokens with either issuer spelling.
const (
	googleIssuer     = "https://accounts.google.com"
	googleIssuerBare = "accounts.google.com"
)

// NewGoogleVerifier checks signature and expiry through go-oidc; issuer and audience are
// checked here because Google uses two issuer spellings and clients use several client IDs.
func NewGoogleVerifier(clientIDs []string, keys oidc.KeySet) GoogleVerifier {
	return &googleVerifier{
		clientIDs: clientIDs,
		verifier: oidc.NewVerifier(googleIssuer, keys, &oidc.Config{
			SkipClientIDCheck:    true,
			SkipIssuerCheck:      true,
			SupportedSigningAlgs: []string{oidc.RS256},
		}),
	}
}

func (g *googleVerifier) Verify(ctx context.Context, idToken string) (GoogleIdentity, error) {
	tok, err := g.verifier.Verify(ctx, idToken)
	if err != nil {
		return GoogleIdentity{}, ErrInvalidCredentials
	}
	if tok.Issuer != googleIssuer && tok.Issuer != googleIssuerBare {
		return GoogleIdentity{}, ErrInvalidCredentials
	}
	if !slices.ContainsFunc(tok.Audience, func(a string) bool { return slices.Contains(g.clientIDs, a) }) {
		return GoogleIdentity{}, ErrInvalidCredentials
	}
	var c struct {
		Email         string `json:"email"`
		EmailVerified bool   `json:"email_verified"`
		Name          string `json:"name"`
	}
	if err := tok.Claims(&c); err != nil {
		return GoogleIdentity{}, ErrInvalidCredentials
	}
	email := strings.ToLower(strings.TrimSpace(c.Email))
	if !c.EmailVerified || email == "" || tok.Subject == "" {
		return GoogleIdentity{}, ErrInvalidCredentials
	}
	return GoogleIdentity{Sub: tok.Subject, Email: email, Name: c.Name, IssuedAt: tok.IssuedAt}, nil
}
