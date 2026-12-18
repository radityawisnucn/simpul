-- BR-41 counts active cards only.
-- name: CountActiveCards :one
SELECT count(*) FROM member_cards WHERE user_id = $1 AND deleted_at IS NULL;

-- A new card goes last in the manual order.
-- name: InsertCard :one
INSERT INTO member_cards (id, user_id, name, card_number_enc, card_number_last4, code_format, color, note, sort_order)
VALUES (@id, @user_id, @name, @card_number_enc, @card_number_last4, @code_format, @color, @note,
  (SELECT COALESCE(max(sort_order) + 1, 0) FROM member_cards WHERE user_id = @user_id AND deleted_at IS NULL))
RETURNING *;

-- name: ListCards :many
SELECT * FROM member_cards
WHERE user_id = $1 AND deleted_at IS NULL
ORDER BY is_favorite DESC, sort_order, created_at, id;

-- name: GetCard :one
SELECT * FROM member_cards WHERE user_id = $1 AND id = $2 AND deleted_at IS NULL;

-- The caller holds the row lock (FOR NO KEY UPDATE) so a patch cannot interleave with another one.
-- name: LockCard :one
SELECT * FROM member_cards WHERE user_id = $1 AND id = $2 AND deleted_at IS NULL FOR NO KEY UPDATE;

-- name: UpdateCard :one
UPDATE member_cards SET
  name = @name, card_number_enc = @card_number_enc, card_number_last4 = @card_number_last4,
  code_format = @code_format, color = @color, note = @note, is_favorite = @is_favorite,
  sort_order = @sort_order, updated_at = now()
WHERE user_id = @user_id AND id = @id AND deleted_at IS NULL
RETURNING *;

-- name: DeleteCard :execrows
UPDATE member_cards SET deleted_at = now(), updated_at = now()
WHERE user_id = $1 AND id = $2 AND deleted_at IS NULL;
