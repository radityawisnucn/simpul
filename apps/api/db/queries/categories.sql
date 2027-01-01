-- Each with its parts right after it.
-- name: ListCategories :many
SELECT c.*, COALESCE(p.code, '')::text AS parent_code
FROM categories c LEFT JOIN categories p ON p.id = c.parent_id
ORDER BY c.type, COALESCE(p.sort, c.sort), COALESCE(p.code, c.code), c.parent_id IS NOT NULL, c.sort, c.code;

-- name: GetCategory :one
SELECT * FROM categories WHERE id = $1;

-- name: GetCategoryIDByCode :one
SELECT id FROM categories WHERE code = $1;
