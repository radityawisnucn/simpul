-- name: ListCategories :many
SELECT * FROM categories ORDER BY type DESC, sort, code;

-- name: GetCategory :one
SELECT * FROM categories WHERE id = $1;
