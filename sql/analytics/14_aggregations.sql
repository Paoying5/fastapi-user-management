-- PostgreSQL | Reference 02: COUNT, FILTER, GROUP BY, HAVING, percentages.

-- Example A: user distribution by role and account status.
SELECT role, is_active,
       COUNT(*) AS total_users
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY role, is_active
ORDER BY role, is_active DESC;

-- Example B: post mix, denominator = ALL posts in this cohort.
WITH cohort_posts AS (
    SELECT p.status
    FROM posts p JOIN users u ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT status, COUNT(*) AS post_count,
       ROUND(COUNT(*) * 100.0 / NULLIF(SUM(COUNT(*)) OVER (), 0), 2) AS share_pct
FROM cohort_posts
GROUP BY status
ORDER BY post_count DESC, status;

-- Example C: users with at least 5 posts (HAVING filters after GROUP BY).
SELECT u.id AS user_id, COUNT(p.id) AS post_count
FROM users u
LEFT JOIN posts p ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY u.id
HAVING COUNT(p.id) >= 5
ORDER BY post_count DESC, u.id
LIMIT 20;

-- Example D: average posts including zero-post users.
WITH counts AS (
  SELECT u.id, COUNT(p.id) AS post_count
  FROM users u LEFT JOIN posts p ON p.user_id = u.id
  WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  GROUP BY u.id
)
SELECT COUNT(*) AS total_users,
       COUNT(*) FILTER (WHERE post_count > 0) AS posting_users,
       ROUND(AVG(post_count), 2) AS avg_posts_per_all_users,
       ROUND(AVG(post_count) FILTER (WHERE post_count > 0), 2) AS avg_posts_per_posting_user
FROM counts;