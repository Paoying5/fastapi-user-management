-- SQL CHALLENGE Q009
-- Muc tieu: Tim 10 draft posts cua cohort.
-- Ky nang: INNER JOIN / WHERE / ORDER BY / LIMIT
-- READ-ONLY

SELECT
    p.id AS post_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft'
ORDER BY p.created_at DESC
LIMIT 10;


---- Tìm 20 draft posts của cohort
SELECT
    p.id AS post_id,
    p.user_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft'
ORDER BY p.created_at DESC
LIMIT 20;


---Tìm 10 published và draft posts
SELECT
    p.id AS post_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status IN ('published', 'draft')
ORDER BY p.created_at DESC
LIMIT 10;


---Tìm posts có status khác draft

SELECT
    p.id AS post_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status <> 'draft'
ORDER BY p.created_at DESC
LIMIT 10;


---Tìm draft posts của active users
SELECT
    p.id AS post_id,
    p.user_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND u.is_active = TRUE
  AND p.status = 'draft'
ORDER BY p.created_at DESC
LIMIT 10;

---Đếm tổng số draft posts của cohort
SELECT
    COUNT(*) AS total_draft_posts
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft';

--- Đếm số draft posts của từng user
SELECT
    u.id AS user_id,
    COUNT(p.id) AS total_draft_posts
FROM users AS u
INNER JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft'
GROUP BY u.id
ORDER BY total_draft_posts DESC;


---Tìm users có ít nhất 3 draft posts
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS total_draft_posts
FROM users AS u
INNER JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft'
GROUP BY
    u.id,
    u.email
HAVING COUNT(p.id) >= 3
ORDER BY total_draft_posts DESC;



---Phân loại users theo số draft posts

WITH draft_stats AS (
    SELECT
        u.id AS user_id,
        COUNT(p.id) AS total_drafts
    FROM users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
       AND p.status = 'draft'
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY u.id
)
SELECT
    user_id,
    total_drafts,
    CASE
        WHEN total_drafts >= 10 THEN 'High'
        WHEN total_drafts >= 5 THEN 'Medium'
        ELSE 'Low'
    END AS draft_category
FROM draft_stats
ORDER BY total_drafts DESC;


---Tìm 5 users có nhiều draft posts nhất
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS total_drafts
FROM users AS u
INNER JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'draft'
GROUP BY
    u.id,
    u.email
ORDER BY total_drafts DESC, u.id
LIMIT 5;


---So sánh draft và published posts của từng user
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) FILTER (
        WHERE p.status = 'draft'
    ) AS draft_posts,
    COUNT(p.id) FILTER (
        WHERE p.status = 'published'
    ) AS published_posts,
    COUNT(p.id) AS total_posts
FROM users AS u
LEFT JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY
    u.id,
    u.email
ORDER BY total_posts DESC;
