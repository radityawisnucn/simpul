# ADR-0013: Auth libraries: golang-jwt, x/crypto argon2, flutter_secure_storage

Date: 2026-12-04. Status: Accepted.

## Context
ADR-0011 fixes the token model (HS256 access JWT, rotating refresh, Argon2id). TKT-03 needs concrete libraries on the API and on Android, and each is a new dependency.

## Decision
- API JWT: `github.com/golang-jwt/jwt/v5`, parsed with pinned method HS256, required issuer and required expiry.
- API passwords: `golang.org/x/crypto/argon2` (Argon2id, 64 MiB, t=3, p=2, 16-byte salt, 32-byte key, PHC string so parameters travel with the hash). Passwords must be 10 to 128 runes and not in an embedded list of common passwords (SecLists NCSC 100k, lines of 10+ runes, MIT).
- Mobile token storage: `flutter_secure_storage` (Android Keystore backed).

## Consequences
Three maintained dependencies with small surface. The common-password list adds about 100 KB to the binary. Parameter changes only affect new hashes.

## Alternatives
Hand-rolled JWT (rejected: algorithm-confusion and validation bugs are easy to write); bcrypt (rejected: 72-byte limit, not memory-hard, contradicts ADR-0011); `shared_preferences` for tokens (rejected: plaintext on disk).
