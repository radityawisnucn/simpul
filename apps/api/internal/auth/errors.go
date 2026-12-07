package auth

import "errors"

var (
	ErrUnauthenticated    = errors.New("unauthenticated")
	ErrInvalidCredentials = errors.New("invalid credentials")
	ErrRefreshReused      = errors.New("refresh token reused")
	ErrEmailTaken         = errors.New("email taken")
	ErrDemoRestricted     = errors.New("demo restricted")
	ErrOTPInvalid         = errors.New("otp invalid")
)

type FieldError struct{ Field, Code string }

type ValidationError struct{ Fields []FieldError }

func (e *ValidationError) Error() string { return "validation failed" }
