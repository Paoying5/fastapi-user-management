-- PostgreSQL | Reference 04: ROW_NUMBER, LAG, running sum, rolling 3 months.
-- Month is expressed in UTC to align with the Python examples.

-- Example A: calendar-complete monthly post time series.
WITH month_counts AS (
    SELECT DATE_TRUNC('month', p.created_at AT TIME ZONE 'UTC')::date AS month,
           COUNT(*) AS posts
    FROM posts p JOIN users u ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY 1
), calendar AS (
    SELECT generate_series(MIN(month)::timestamp, MAX(month)::timestamp, INTERVAL '1 month')::date AS month
    FROM month_counts
), series AS (
    SELECT c.month, COALESCE(m.posts, 0) AS posts
    FROM calendar c LEFT JOIN month_counts m ON m.month = c.month
)
SELECT TO_CHAR(month, 'YYYY-MM') AS month,
       posts,
       LAG(posts) OVER (ORDER BY month) AS prior_month_posts,
       SUM(posts) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_posts,
       ROUND(AVG(posts) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS avg_3_months
FROM series
ORDER BY month;

-- Example B: deterministic rank of active creators (post_count desc, id asc).
WITH counts AS (
    SELECT u.id, COUNT(p.id) AS post_count
    FROM users u LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
)
SELECT id AS user_id, post_count,
       ROW_NUMBER() OVER (ORDER BY post_count DESC, id ASC) AS position,
       RANK() OVER (ORDER BY post_count DESC) AS rank_with_ties,
       DENSE_RANK() OVER (ORDER BY post_count DESC) AS dense_rank
FROM counts
WHERE post_count > 0
ORDER BY position
LIMIT 20;

-- Example C: first post per user (stable order for same timestamps).
WITH ranked AS (
    SELECT p.user_id, p.id AS post_id, p.created_at,
           ROW_NUMBER() OVER (
               PARTITION BY p.user_id ORDER BY p.created_at ASC, p.id ASC
           ) AS post_sequence
    FROM posts p JOIN users u ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT user_id, post_id, created_at
FROM ranked
WHERE post_sequence = 1
ORDER BY user_id
LIMIT 20;