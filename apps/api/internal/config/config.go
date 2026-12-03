// Package config reads the API configuration from environment variables (spec 15.2).
package config

import (
	"errors"
	"fmt"
)

type Config struct {
	AppEnv      string
	DatabaseURL string
	HTTPAddr    string
	LogLevel    string
	AppOrigin   string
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
		AppOrigin:   or("APP_ORIGIN", "http://localhost:5000"),
	}
	if c.DatabaseURL == "" {
		return Config{}, errors.New("config: DATABASE_URL is required")
	}
	switch c.AppEnv {
	case "local", "staging", "prod":
	default:
		return Config{}, fmt.Errorf("config: APP_ENV must be local, staging or prod, got %q", c.AppEnv)
	}
	return c, nil
}
