package config_test

import (
	"strings"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/config"
)

func env(m map[string]string) func(string) string {
	return func(k string) string { return m[k] }
}

func TestLoad_RequiresDatabaseURL(t *testing.T) {
	_, err := config.Load(env(nil))
	if err == nil || !strings.Contains(err.Error(), "DATABASE_URL") {
		t.Fatalf("want error mentioning DATABASE_URL, got %v", err)
	}
}

func TestLoad_Defaults(t *testing.T) {
	c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x"}))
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
	_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "APP_ENV": "dev"}))
	if err == nil {
		t.Fatal("want error for APP_ENV=dev")
	}
}

func TestLoad_RejectsMalformedAppOrigin(t *testing.T) {
	for _, origin := range []string{"https://app.example/", "https://app.example/path", "app.example", "ftp://app.example"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "APP_ORIGIN": origin}))
		if err == nil || !strings.Contains(err.Error(), "APP_ORIGIN") {
			t.Errorf("APP_ORIGIN=%q: want error mentioning APP_ORIGIN, got %v", origin, err)
		}
	}
}

func TestLoad_RequiresAppOriginOutsideLocal(t *testing.T) {
	for _, appEnv := range []string{"staging", "prod"} {
		_, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "APP_ENV": appEnv}))
		if err == nil || !strings.Contains(err.Error(), "APP_ORIGIN") {
			t.Errorf("APP_ENV=%s without APP_ORIGIN: want error, got %v", appEnv, err)
		}
	}
}

func TestLoad_AcceptsOriginWithPort(t *testing.T) {
	c, err := config.Load(env(map[string]string{"DATABASE_URL": "postgres://x", "APP_ENV": "prod", "APP_ORIGIN": "https://app.example:8443"}))
	if err != nil || c.AppOrigin != "https://app.example:8443" {
		t.Fatalf("got %+v, %v", c, err)
	}
}
