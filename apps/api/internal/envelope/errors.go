package envelope

import "errors"

var (
	ErrNotFound        = errors.New("envelope not found")
	ErrNameTaken       = errors.New("envelope name taken")
	ErrLimitReached    = errors.New("envelope limit reached")
	ErrVersionConflict = errors.New("envelope version conflict")
	ErrNotEmpty        = errors.New("envelope not empty")
	ErrArchived        = errors.New("envelope archived")
	ErrSystem          = errors.New("not allowed on Free Funds")
)
