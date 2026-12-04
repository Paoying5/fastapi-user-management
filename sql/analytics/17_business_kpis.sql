-- PostgreSQL | Reference 05: metric definitions + top 10% POSTING creators.
-- Denominators are explicit, to avoid misleading portfolio claims.

-- KPI A: participation and publishing rate, including zero-post users.
WITH counts AS (
    SELECT u.id, COUNT(p.id) AS post_count
    FROM users u LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
)
SELECT COUNT(*) AS users_in_cohort,
       COUNT(*) FILTER (WHERE post_count > 0) AS posting_users,
       COALESCE(ROUND(100.0 * COUNT(*) FILTER (WHERE post_count > 0) / NULLIF(COUNT(*), 0), 2), 0) AS posting_rate_pct,
       COALESCE(ROUND(AVG(post_count), 2), 0) AS avg_posts_all_users,
       COALESCE(ROUND(AVG(post_count) FILTER (WHERE post_count > 0), 2), 0) AS avg_posts_posting_users
FROM counts;

-- KPI B: exactly CEIL(10% * posting_creators), not 10% of ALL users.
WITH counts AS (
    SELECT u.id, COUNT(p.id) AS post_count
    FROM users u LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
), ranked AS (
    SELECT id, post_count,
           ROW_NUMBER() OVER (ORDER BY post_count DESC, id ASC) AS pos,
           COUNT(*) OVER () AS creator_n
    FROM counts WHERE post_count > 0
), summary AS (
    SELECT COUNT(*) AS posting_creators,
           COALESCE(MAX(CEIL(creator_n * 0.10)), 0)::int AS top_creator_count,
           COALESCE(SUM(post_count) FILTER (WHERE pos <= CEIL(creator_n * 0.10)), 0) AS top_posts,
           COALESCE(SUM(post_count), 0) AS all_posts
    FROM ranked
)
SELECT posting_creators, top_creator_count, top_posts, all_posts,
       COALESCE(ROUND(100.0 * top_posts / NULLIF(all_posts, 0), 2), 0) AS share_pct
FROM summary;

-- KPI C: share of PUBLISHED posts within the cohort.
WITH posts_in_cohort AS (
    SELECT p.status
    FROM posts p JOIN users u ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT COUNT(*) AS all_posts,
       COUNT(*) FILTER (WHERE status = 'published') AS published_posts,
       COALESCE(ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'published')
           / NULLIF(COUNT(*), 0), 2), 0) AS published_rate_pct
FROM posts_in_cohort;