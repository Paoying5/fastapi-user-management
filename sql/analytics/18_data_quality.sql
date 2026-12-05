WITH cohort_users AS (
    select id, role, created_at
    from users
    where email like 'analytics\_user\_%@example.com' ESCAPE '\'
), cohort_posts as(
    SELECT p.id, p.user_id, p.status, p.created_at, p.updated_at
    FROM posts p JOIN cohort_users u ON p.user_id = u.id
)
SELECT 'duplicate_user_id' AS check_name,
       COUNT(*) - COUNT(DISTINCT id) AS issue_count FROM cohort_users
UNION ALL
SELECT 'duplicate_post_id',
       COUNT(*) - COUNT(DISTINCT id) FROM cohort_posts
UNION ALL
SELECT 'invalid_role', COUNT(*) FILTER (WHERE role NOT IN ('user', 'admin')) FROM cohort_users
UNION ALL
SELECT 'invalid_status', COUNT(*) FILTER (WHERE status NOT IN ('draft', 'published', 'archived')) FROM cohort_posts
UNION ALL
SELECT 'post_updated_before_created',
       COUNT(*) FILTER (WHERE updated_at < created_at) FROM cohort_posts;

-- This checks ALL posts for orphans; the database FK should prevent them.
SELECT COUNT(*) AS orphan_posts
FROM posts p LEFT JOIN users u ON u.id = p.user_id
WHERE u.id IS NULL;

-- SQL query plan example, does not write data:
EXPLAIN SELECT p.id, p.user_id
FROM posts p
WHERE p.user_id = 1
ORDER BY p.id DESC LIMIT 10;