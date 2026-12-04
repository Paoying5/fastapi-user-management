with cohort as(
    select id, role, is_active
    from users
    where email like 'analytics\_user\_%@example.com' escape '\'
), counts as(
    select u.id, u.role, u.is_active, count(p.id) as post_count
    from cohort u left join posts p on p.user_id = u.id
    group by u.id, u.role, u.is_active
)
select id as user_id, role, is_active, post_count
from counts 
order by post_count asc, id asc
limit 20;

-- Example B: user engagement segments (mutually exclusive ranges).
WITH counts AS (
    SELECT u.id, COUNT(p.id) AS post_count
    FROM users u LEFT JOIN posts p ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
), segmented AS (
    SELECT id, post_count,
           CASE
               WHEN post_count = 0 THEN '0'
               WHEN post_count = 1 THEN '1'
               WHEN post_count BETWEEN 2 AND 5 THEN '2-5'
               WHEN post_count BETWEEN 6 AND 10 THEN '6-10'
               ELSE '11+'
           END AS segment
    FROM counts
)
SELECT segment, COUNT(*) AS users, SUM(post_count) AS total_posts
FROM segmented
GROUP BY segment
ORDER BY MIN(post_count), segment;

-- Example C: users with no posts, LEFT JOIN + IS NULL.
SELECT u.id AS user_id, u.role
FROM users u LEFT JOIN posts p ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.id IS NULL
ORDER BY u.id
LIMIT 20;