package card

import "errors"

var (
	ErrNotFound     = errors.New("card not found")
	ErrLimitReached = errors.New("card limit reached")
)
