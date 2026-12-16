-- One request per key at a time; the lock ends with the transaction (ADR-0007).
-- name: LockIdempotencyKey :exec
SELECT pg_advisory_xact_lock(hashtextextended($1::text, 0));

-- A key older than 24 hours counts as absent (BR-13); the hourly job deletes it later.
-- name: GetIdempotencyKey :one
SELECT request_hash, response_body FROM idempotency_keys
WHERE user_id = $1 AND key = $2 AND created_at > now() - interval '24 hours';

-- The conflict branch only meets an expired row, because the caller found no valid one under the key lock.
-- name: PutIdempotencyKey :exec
INSERT INTO idempotency_keys (user_id, key, request_hash, response_status, response_body)
VALUES ($1, $2, $3, $4, $5)
ON CONFLICT (user_id, key) DO UPDATE SET
  request_hash = EXCLUDED.request_hash, response_status = EXCLUDED.response_status,
  response_body = EXCLUDED.response_body, created_at = now();

-- name: DeleteExpiredIdempotencyKeys :execrows
DELETE FROM idempotency_keys WHERE created_at <= now() - interval '24 hours';
