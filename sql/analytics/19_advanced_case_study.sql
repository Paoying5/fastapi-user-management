-- PostgreSQL | Reference 07: Advanced reporting from the existing users/posts schema.
-- Read-only. Default scope is the synthetic analytics cohort.
-- Never select email/password/full_name/content for this lab.

-- A. Monthly registrations by role (UTC).
WITH cohort_users AS (
    SELECT id, role, created_at
    FROM users
    WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT DATE_TRUNC('month', created_at AT TIME ZONE 'UTC')::date AS month,
       role,
       COUNT(*) AS new_users
FROM cohort_users
GROUP BY 1, 2
ORDER BY 1, 2;

-- B. Monthly post status mix. Share denominator = all posts in the same month.
WITH monthly_status AS (
    SELECT DATE_TRUNC('month', p.created_at AT TIME ZONE 'UTC')::date AS month,
           p.status,
           COUNT(*) AS posts
    FROM posts p
    JOIN users u ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY 1, 2
)
SELECT month, status, posts,
       ROUND(100.0 * posts / NULLIF(SUM(posts) OVER (PARTITION BY month), 0), 2) AS share_pct
FROM monthly_status
ORDER BY month, status;

-- C. Posting participation by role. LEFT JOIN keeps users with zero posts.
WITH per_user AS (
    SELECT u.id, u.role, COUNT(p.id) AS post_count
    FROM users u
    LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id, u.role
)
SELECT role,
       COUNT(*) AS all_users,
       COUNT(*) FILTER (WHERE post_count > 0) AS posting_users,
       ROUND(100.0 * COUNT(*) FILTER (WHERE post_count > 0)
             / NULLIF(COUNT(*), 0), 2) AS posting_rate_pct,
       ROUND(AVG(post_count), 2) AS avg_posts_per_user
FROM per_user
GROUP BY role
ORDER BY role;

-- D. First and last post timestamp for each posting user.
SELECT p.user_id,
       MIN(p.created_at) AS first_post_at,
       MAX(p.created_at) AS last_post_at,
       COUNT(*) AS total_posts
FROM posts p
JOIN users u ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY p.user_id
ORDER BY total_posts DESC, p.user_id ASC
LIMIT 20;

-- E. Median and P90 post count across ALL cohort users, including zero-post users.
WITH per_user AS (
    SELECT u.id, COUNT(p.id) AS post_count
    FROM users u
    LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
)
SELECT COUNT(*) AS users_in_scope,
       ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY post_count))::numeric, 2) AS median_posts,
       ROUND((PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY post_count))::numeric, 2) AS p90_posts
FROM per_user;
