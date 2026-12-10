package config_test

import (
	"reflect"
	"strings"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/config"
)

func env(m map[string]string) func(string) string {
	return func(k string) string { return m[k] }
}

func TestLoad_RequiresDatabaseURL(t *testing.T) {
	_, err := config.Load(env(map[string]string{"JWT_SECRET": secret32}))
	if err == nil || !strings.Contains(err.Error(), "DATABASE_URL") {
		t.Fatalf("want error mentioning DATABASE_URL, got %v", err)
	}
}

func TestLoad_Defaults(t *testing.T) {
	c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32}))
	if err != nil {
		t.Fatal(err)
	}
	if c.AppEnv != "local" || c.HTTPAddr != ":8080" || c.AppOrigin != "http://localhost:5050" || c.LogLevel != "info" {
		t.Fatalf("unexpected defaults: %+v", c)
	}
	if c.DatabaseURL != "postgres://x" {
		t.Fatalf("DatabaseURL = %q", c.DatabaseURL)
	}
}

func TestLoad_RejectsUnknownAppEnv(t *testing.T) {
	_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": "dev"}))
	if err == nil {
		t.Fatal("want error for APP_ENV=dev")
	}
}

func TestLoad_RejectsMalformedAppOrigin(t *testing.T) {
	for _, origin := range []string{"https://app.example/", "https://app.example/path", "app.example", "ftp://app.example"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ORIGIN": origin}))
		if err == nil || !strings.Contains(err.Error(), "APP_ORIGIN") {
			t.Errorf("APP_ORIGIN=%q: want error mentioning APP_ORIGIN, got %v", origin, err)
		}
	}
}

func TestLoad_RequiresAppOriginOutsideLocal(t *testing.T) {
	for _, appEnv := range []string{"staging", "prod"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": appEnv}))
		if err == nil || !strings.Contains(err.Error(), "APP_ORIGIN") {
			t.Errorf("APP_ENV=%s without APP_ORIGIN: want error, got %v", appEnv, err)
		}
	}
}

func TestLoad_GoogleClientIDs(t *testing.T) {
	base := map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32}
	base["GOOGLE_CLIENT_IDS"] = " a , ,b "
	c, err := config.Load(env(base))
	if err != nil || !reflect.DeepEqual(c.GoogleClientIDs, []string{"a", "b"}) {
		t.Fatalf("got %q, %v", c.GoogleClientIDs, err)
	}
	for _, appEnv := range []string{"staging", "prod"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": appEnv,
			"APP_ORIGIN": "https://app.example", "GOOGLE_CLIENT_IDS": " , "}))
		if err == nil || !strings.Contains(err.Error(), "GOOGLE_CLIENT_IDS") {
			t.Errorf("APP_ENV=%s without ids: want GOOGLE_CLIENT_IDS error, got %v", appEnv, err)
		}
	}
}

func TestLoad_MailSettings(t *testing.T) {
	full := map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": "staging",
		"APP_ORIGIN": "https://app.example", "GOOGLE_CLIENT_IDS": "a", "RESEND_API_KEY": "k", "MAIL_FROM": "Simpul <n@app.example>"}
	c, err := config.Load(env(full))
	if err != nil || c.ResendAPIKey != "k" || c.MailFrom != "Simpul <n@app.example>" {
		t.Fatalf("got %+v, %v", c, err)
	}
	for _, key := range []string{"RESEND_API_KEY", "MAIL_FROM"} {
		m := map[string]string{}
		for k, v := range full {
			if k != key {
				m[k] = v
			}
		}
		if _, err := config.Load(env(m)); err == nil || !strings.Contains(err.Error(), key) {
			t.Errorf("staging without %s: want error, got %v", key, err)
		}
	}
	if _, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32})); err != nil {
		t.Errorf("local without mail settings: %v", err)
	}
}

func TestLoad_AcceptsOriginWithPort(t *testing.T) {
	c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": "prod", "APP_ORIGIN": "https://app.example:8443", "GOOGLE_CLIENT_IDS": "a", "RESEND_API_KEY": "k", "MAIL_FROM": "f"}))
	if err != nil || c.AppOrigin != "https://app.example:8443" {
		t.Fatalf("got %+v, %v", c, err)
	}
}

const secret32 = "0123456789abcdef0123456789abcdef"

func TestLoad_JWTSecret(t *testing.T) {
	base := map[string]string{"DATABASE_URL": "postgres://x"}
	if _, err := config.Load(env(base)); err == nil || !strings.Contains(err.Error(), "JWT_SECRET") {
		t.Fatalf("missing secret: want JWT_SECRET error, got %v", err)
	}
	base["JWT_SECRET"] = secret32[:31]
	if _, err := config.Load(env(base)); err == nil || !strings.Contains(err.Error(), "JWT_SECRET") {
		t.Fatalf("31 bytes: want JWT_SECRET error, got %v", err)
	}
	base["JWT_SECRET"] = secret32
	c, err := config.Load(env(base))
	if err != nil {
		t.Fatal(err)
	}
	if string(c.JWTSecret) != secret32 {
		t.Fatalf("JWTSecret = %q", c.JWTSecret)
	}
}

func TestLoad_CookieSecure(t *testing.T) {
	for appEnv, want := range map[string]bool{"local": false, "staging": true, "prod": true} {
		c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "APP_ENV": appEnv, "APP_ORIGIN": "https://app.example", "GOOGLE_CLIENT_IDS": "a", "RESEND_API_KEY": "k", "MAIL_FROM": "f"}))
		if err != nil {
			t.Fatal(err)
		}
		if c.CookieSecure != want {
			t.Errorf("APP_ENV=%s: CookieSecure = %v, want %v", appEnv, c.CookieSecure, want)
		}
	}
}

func TestLoad_TrustedProxyCIDRs(t *testing.T) {
	base := map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32}
	c, err := config.Load(env(base))
	if err != nil || c.TrustedProxyCIDRs != nil || c.ClientIPHeader != "" {
		t.Fatalf("unset: %+v, %v", c, err)
	}
	base["TRUSTED_PROXY_CIDRS"] = "172.16.0.0/12, 10.0.0.0/8"
	base["CLIENT_IP_HEADER"] = "CF-Connecting-IP"
	c, err = config.Load(env(base))
	if err != nil {
		t.Fatal(err)
	}
	if want := []string{"172.16.0.0/12", "10.0.0.0/8"}; !reflect.DeepEqual(c.TrustedProxyCIDRs, want) {
		t.Fatalf("TrustedProxyCIDRs = %v, want %v", c.TrustedProxyCIDRs, want)
	}
	if c.ClientIPHeader != "CF-Connecting-IP" {
		t.Fatalf("ClientIPHeader = %q", c.ClientIPHeader)
	}
}

func TestLoad_RejectsInvalidTrustedProxyCIDR(t *testing.T) {
	_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "TRUSTED_PROXY_CIDRS": "10.0.0.0/8,nope"}))
	if err == nil || !strings.Contains(err.Error(), "TRUSTED_PROXY_CIDRS") {
		t.Fatalf("want error mentioning TRUSTED_PROXY_CIDRS, got %v", err)
	}
}

func TestLoad_TrustedProxiesAndClientIPHeaderGoTogether(t *testing.T) {
	for name, extra := range map[string]map[string]string{
		"cidrs without header": {"TRUSTED_PROXY_CIDRS": "10.0.0.0/8"},
		"header without cidrs": {"CLIENT_IP_HEADER": "CF-Connecting-IP"},
	} {
		m := map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32}
		for k, v := range extra {
			m[k] = v
		}
		_, err := config.Load(env(m))
		if err == nil || !strings.Contains(err.Error(), "TRUSTED_PROXY_CIDRS") || !strings.Contains(err.Error(), "CLIENT_IP_HEADER") {
			t.Errorf("%s: want error naming both keys, got %v", name, err)
		}
	}
}

func TestLoad_TrimsClientIPHeader(t *testing.T) {
	c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "TRUSTED_PROXY_CIDRS": "10.0.0.0/8", "CLIENT_IP_HEADER": "  CF-Connecting-IP "}))
	if err != nil {
		t.Fatal(err)
	}
	if c.ClientIPHeader != "CF-Connecting-IP" {
		t.Fatalf("ClientIPHeader = %q", c.ClientIPHeader)
	}
}

func TestLoad_RejectsMatchAllTrustedProxyCIDR(t *testing.T) {
	for _, cidr := range []string{"0.0.0.0/0", "::/0"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "JWT_SECRET": secret32, "TRUSTED_PROXY_CIDRS": cidr, "CLIENT_IP_HEADER": "X-Forwarded-For"}))
		if err == nil || !strings.Contains(err.Error(), "TRUSTED_PROXY_CIDRS") {
			t.Errorf("%s: want error mentioning TRUSTED_PROXY_CIDRS, got %v", cidr, err)
		}
	}
}
