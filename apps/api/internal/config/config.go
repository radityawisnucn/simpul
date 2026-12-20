// Package config reads the API configuration from environment variables (spec 15.2).
package config

import (
	"encoding/base64"
	"errors"
	"fmt"
	"net"
	"net/url"
	"strconv"
	"strings"
)

type Config struct {
	AppEnv      string
	DatabaseURL string
	HTTPAddr    string
	LogLevel    string
	AppOrigin   string
	JWTSecret   []byte
	// CardEncKey seals member card numbers (AES-256-GCM, FR-CRD-06); 32 bytes, given as base64.
	CardEncKey []byte
	// CookieSecure is false only for local, where the API is served over plain http.
	CookieSecure bool
	// GoogleClientIDs are the OAuth client IDs whose ID tokens are accepted (web, Android).
	GoogleClientIDs []string
	// ResendAPIKey and MailFrom send password-reset mail (ADR-0016); empty only in local, where a file mailer is used.
	ResendAPIKey string
	MailFrom     string
	// TrustedProxyCIDRs are the peers allowed to tell the API the client IP; empty trusts nobody.
	TrustedProxyCIDRs []string
	// ClientIPHeader carries the client IP from a trusted proxy (CF-Connecting-IP behind cloudflared).
	ClientIPHeader string
	// AuthPerMinute caps credential routes per client IP; UserPerMinute caps authenticated calls per user (FR-SYS-03).
	AuthPerMinute int
	UserPerMinute int
}

// Load takes getenv so tests can pass a map instead of touching the process environment.
func Load(getenv func(string) string) (Config, error) {
	or := func(key, def string) string {
		if v := getenv(key); v != "" {
			return v
		}
		return def
	}
	c := Config{
		AppEnv:      or("APP_ENV", "local"),
		DatabaseURL: getenv("DATABASE_URL"),
		HTTPAddr:    or("HTTP_ADDR", ":8080"),
		LogLevel:    or("LOG_LEVEL", "info"),
		AppOrigin:   or("APP_ORIGIN", "http://localhost:5050"),
	}
	c.JWTSecret = []byte(getenv("JWT_SECRET"))
	c.ResendAPIKey = getenv("RESEND_API_KEY")
	c.MailFrom = getenv("MAIL_FROM")
	c.ClientIPHeader = strings.TrimSpace(getenv("CLIENT_IP_HEADER"))
	c.CookieSecure = c.AppEnv != "local"
	for _, id := range strings.Split(getenv("GOOGLE_CLIENT_IDS"), ",") {
		if id = strings.TrimSpace(id); id != "" {
			c.GoogleClientIDs = append(c.GoogleClientIDs, id)
		}
	}
	for _, cidr := range strings.Split(getenv("TRUSTED_PROXY_CIDRS"), ",") {
		if cidr = strings.TrimSpace(cidr); cidr == "" {
			continue
		}
		_, n, err := net.ParseCIDR(cidr)
		if err != nil {
			return Config{}, errors.New("config: TRUSTED_PROXY_CIDRS must be comma-separated CIDRs such as 10.0.0.0/8")
		}
		if ones, _ := n.Mask.Size(); ones == 0 {
			return Config{}, errors.New("config: TRUSTED_PROXY_CIDRS must not trust every address (0.0.0.0/0 or ::/0)")
		}
		c.TrustedProxyCIDRs = append(c.TrustedProxyCIDRs, cidr)
	}
	var err error
	if c.AuthPerMinute, c.UserPerMinute, err = parseRateLimits(getenv("RATE_LIMITS")); err != nil {
		return Config{}, err
	}
	if (len(c.TrustedProxyCIDRs) == 0) != (c.ClientIPHeader == "") {
		return Config{}, errors.New("config: TRUSTED_PROXY_CIDRS and CLIENT_IP_HEADER must be set together or both left empty")
	}
	if c.DatabaseURL == "" {
		return Config{}, errors.New("config: DATABASE_URL is required")
	}
	if len(c.JWTSecret) < 32 {
		return Config{}, errors.New("config: JWT_SECRET is required and must be at least 32 bytes")
	}
	switch c.AppEnv {
	case "local", "staging", "prod":
	default:
		return Config{}, fmt.Errorf("config: APP_ENV must be local, staging or prod, got %q", c.AppEnv)
	}
	key, err := base64.StdEncoding.DecodeString(strings.TrimSpace(getenv("CARD_ENC_KEY")))
	if err != nil || len(key) != 32 {
		return Config{}, errors.New("config: CARD_ENC_KEY is required in every environment: 32 random bytes, base64 (openssl rand -base64 32)")
	}
	c.CardEncKey = key
	if c.AppEnv != "local" && getenv("APP_ORIGIN") == "" {
		return Config{}, errors.New("config: APP_ORIGIN is required outside local")
	}
	if c.AppEnv != "local" && len(c.GoogleClientIDs) == 0 {
		return Config{}, errors.New("config: GOOGLE_CLIENT_IDS is required outside local")
	}
	if c.AppEnv != "local" && c.ResendAPIKey == "" {
		return Config{}, errors.New("config: RESEND_API_KEY is required outside local")
	}
	if c.AppEnv != "local" && c.MailFrom == "" {
		return Config{}, errors.New("config: MAIL_FROM is required outside local")
	}
	if err := checkOrigin(c.AppOrigin); err != nil {
		return Config{}, err
	}
	return c, nil
}

// parseRateLimits reads RATE_LIMITS, a comma list of auth=<n> and user=<n> (calls per minute).
// A key that is left out keeps the FR-SYS-03 default.
func parseRateLimits(raw string) (auth, user int, err error) {
	auth, user = 10, 120
	seen := map[string]bool{}
	for _, part := range strings.Split(raw, ",") {
		if part = strings.TrimSpace(part); part == "" {
			continue
		}
		key, val, ok := strings.Cut(part, "=")
		n, convErr := strconv.Atoi(strings.TrimSpace(val))
		key = strings.TrimSpace(key)
		if !ok || convErr != nil || n < 1 || seen[key] || (key != "auth" && key != "user") {
			return 0, 0, errors.New("config: RATE_LIMITS must look like auth=10,user=120 (positive calls per minute, each key at most once)")
		}
		seen[key] = true
		if key == "auth" {
			auth = n
		} else {
			user = n
		}
	}
	return auth, user, nil
}

// checkOrigin requires the exact form browsers send in the Origin header, or CORS fails silently.
func checkOrigin(origin string) error {
	u, err := url.Parse(origin)
	if err != nil || (u.Scheme != "http" && u.Scheme != "https") || u.Host == "" ||
		u.Path != "" || u.RawQuery != "" || u.Fragment != "" || u.User != nil {
		return fmt.Errorf("config: APP_ORIGIN must be scheme://host[:port] with no path or trailing slash, got %q", origin)
	}
	return nil
}
