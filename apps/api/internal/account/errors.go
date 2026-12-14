package account

import "errors"

var (
	ErrNotFound         = errors.New("account not found")
	ErrNameTaken        = errors.New("account name taken")
	ErrLimitReached     = errors.New("account limit reached")
	ErrVersionConflict  = errors.New("account version conflict")
	ErrAccountNotEmpty  = errors.New("account not empty")
	ErrArchived         = errors.New("account archived")
	ErrCurrencyMismatch = errors.New("budgeted account needs base currency")
)
