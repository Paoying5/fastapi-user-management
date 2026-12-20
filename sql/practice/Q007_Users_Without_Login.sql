WITH inactive_login_users AS (
    SELECT
        u.id,
        u.email,
        u.last_login_at,
        u.created_at
    FROM users u
    WHERE ...
)

SELECT
    id,
    last_login_at
FROM inactive_login_users
ORDER BY created_at
LIMIT 10;


SELECT
    u.id,
    u.email
FROM users u
LEFT JOIN posts p
    ON u.id = p.user_id
WHERE ...




SELECT
    u.id,
    u.email
FROM users u
WHERE u.last_login_at IS NULL
  AND u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND NOT EXISTS (
      SELECT 1
      FROM posts p
      WHERE p.user_id = u.id
  );