// Package db embeds the goose migrations so the binary migrates itself at start (D-04).
package db

import "embed"

//go:embed migrations/*.sql
var Migrations embed.FS
