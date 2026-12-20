-- name: CreateOTP :one
INSERT INTO password_reset_otps (user_id, code_hash, expires_at, created_at)
VALUES ($1, $2, $3, $4)
RETURNING *;

-- Only the newest OTP of a user is ever checked; the row lock serialises concurrent attempts.
-- name: GetLatestOTPForUpdate :one
SELECT * FROM password_reset_otps
WHERE user_id = $1
ORDER BY created_at DESC, id DESC
LIMIT 1
FOR UPDATE;

-- name: IncrementOTPAttempts :exec
UPDATE password_reset_otps SET attempts = attempts + 1 WHERE id = $1 AND user_id = $2;

-- name: MarkOTPUsed :exec
UPDATE password_reset_otps SET used_at = $3 WHERE id = $1 AND user_id = $2;

-- name: CountOTPsSince :one
SELECT count(*) FROM password_reset_otps WHERE user_id = $1 AND created_at >= $2;

-- Global cleanup job, not user-scoped.
-- name: DeleteExpiredOTPs :execrows
DELETE FROM password_reset_otps WHERE expires_at < $1;
