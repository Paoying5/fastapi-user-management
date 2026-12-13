-- PostgreSQL | Reference 08: KPI reconciliation and consistency checks.
-- Read-only; no data changes.

WITH cohort_users AS (
    SELECT id, role, is_active
    FROM users
    WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
),
per_user AS (
    SELECT u.id, u.role, u.is_active, COUNT(p.id) AS post_count
    FROM cohort_users u
    LEFT JOIN posts p ON p.user_id = u.id
    GROUP BY u.id, u.role, u.is_active
),
cohort_posts AS (
    SELECT p.id, p.user_id, p.status
    FROM posts p
    JOIN cohort_users u ON u.id = p.user_id
),
summary AS (
    SELECT
        (SELECT COUNT(*) FROM cohort_users) AS total_users,
        (SELECT COUNT(*) FROM cohort_posts) AS total_posts,
        (SELECT COUNT(*) FROM per_user WHERE post_count > 0) AS posting_users,
        (SELECT COUNT(*) FROM cohort_posts WHERE status = 'published') AS published_posts,
        (SELECT COALESCE(SUM(post_count), 0) FROM per_user) AS posts_from_user_counts,
        (SELECT COUNT(*) FROM cohort_posts) AS posts_from_status_scope
)
SELECT total_users,
       total_posts,
       posting_users,
       ROUND(100.0 * posting_users / NULLIF(total_users, 0), 2) AS posting_rate_pct,
       published_posts,
       ROUND(100.0 * published_posts / NULLIF(total_posts, 0), 2) AS published_rate_pct,
       posts_from_user_counts - total_posts AS user_count_difference,
       posts_from_status_scope - total_posts AS scope_difference
FROM summary;