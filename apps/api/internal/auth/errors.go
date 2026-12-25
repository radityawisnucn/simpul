package auth

import "errors"

var (
	ErrUnauthenticated    = errors.New("unauthenticated")
	ErrInvalidCredentials = errors.New("invalid credentials")
	ErrRefreshReused      = errors.New("refresh token reused")
	ErrEmailTaken         = errors.New("email taken")
	ErrDemoRestricted     = errors.New("demo restricted")
	ErrOTPInvalid         = errors.New("otp invalid")
	ErrSpaceNotFound      = errors.New("space not found")
	ErrSpaceLimit         = errors.New("space limit reached")
	ErrSpaceRestricted    = errors.New("not available inside a space")
)

type FieldError struct{ Field, Code string }

type ValidationError struct{ Fields []FieldError }

func (e *ValidationError) Error() string { return "validation failed" }
