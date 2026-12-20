--- cohort user ----
select 
    u.id,
    u.email,
    u.role, 
    u.is_active
from users as u
where u.email like 'analytics\_user\_%@example.com' ESCAPE '\';


--- Published posts
SELECT
    p.id AS post_id,
    p.user_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'published'
ORDER BY p.created_at DESC
LIMIT 10;


--- Tìm các users đang hoạt động
SELECT
    u.id,
    u.email,
    u.role
FROM users AS u
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND u.is_active = TRUE
ORDER BY u.created_at DESC;

--- Tìm posts chưa được xuất bản
SELECT
    p.id,
    p.title,
    p.user_id,
    p.status
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status <> 'published'
ORDER BY p.created_at DESC;


---Tìm posts được tạo trong năm 2025
SELECT
    p.id,
    p.title,
    p.status,
    p.created_at
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.created_at >= DATE '2025-01-01'
  AND p.created_at < DATE '2026-01-01'
ORDER BY p.created_at DESC;


----Đếm số bài viết của từng user
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS total_posts
FROM users AS u
LEFT JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY
    u.id,
    u.email
ORDER BY total_posts DESC;


---Tìm users có nhiều hơn 5 posts

SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS total_posts
FROM users AS u
INNER JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY
    u.id,
    u.email
HAVING COUNT(p.id) > 5
ORDER BY total_posts DESC;



----Đếm số posts theo từng status
SELECT
    p.status,
    COUNT(*) AS total_posts
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY p.status
ORDER BY total_posts DESC;

----Tính số published posts của từng user
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS published_posts
FROM users AS u
LEFT JOIN posts AS p
    ON u.id = p.user_id
   AND p.status = 'published'
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY
    u.id,
    u.email
ORDER BY published_posts DESC;


---Tìm users chưa từng đăng bài

SELECT
    u.id,
    u.email
FROM users AS u
LEFT JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.id IS NULL
ORDER BY u.id;


----Phân loại users theo số lượng posts

WITH user_post_counts AS (
    SELECT
        u.id AS user_id,
        u.email,
        COUNT(p.id) AS total_posts
    FROM users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY
        u.id,
        u.email
)
SELECT
    user_id,
    email,
    total_posts,
    CASE
        WHEN total_posts >= 10 THEN 'High'
        WHEN total_posts >= 5 THEN 'Medium'
        ELSE 'Low'
    END AS activity_level
FROM user_post_counts
ORDER BY total_posts DESC;


----Tìm users có số posts lớn hơn trung bình cohort
WITH user_post_counts AS (
    SELECT
        u.id AS user_id,
        u.email,
        COUNT(p.id) AS total_posts
    FROM users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY
        u.id,
        u.email
)
SELECT
    user_id,
    email,
    total_posts
FROM user_post_counts
WHERE total_posts > (
    SELECT AVG(total_posts)
    FROM user_post_counts
)
ORDER BY total_posts DESC;


---Tìm bài viết mới nhất của từng user
WITH ranked_posts AS (
    SELECT
        p.id AS post_id,
        p.user_id,
        p.title,
        p.status,
        p.created_at,
        ROW_NUMBER() OVER (
            PARTITION BY p.user_id
            ORDER BY p.created_at DESC, p.id DESC
        ) AS row_num
    FROM posts AS p
    INNER JOIN users AS u
        ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT
    post_id,
    user_id,
    title,
    status,
    created_at
FROM ranked_posts
WHERE row_num = 1;



----Xếp hạng users theo số published posts
WITH user_stats AS (
    SELECT
        u.id AS user_id,
        u.email,
        COUNT(p.id) AS published_posts
    FROM users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
       AND p.status = 'published'
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY
        u.id,
        u.email
)
SELECT
    user_id,
    email,
    published_posts,
    DENSE_RANK() OVER (
        ORDER BY published_posts DESC
    ) AS ranking
FROM user_stats
ORDER BY ranking, user_id;


--- Tính tỷ lệ published posts của từng user
SELECT
    u.id AS user_id,
    u.email,
    COUNT(p.id) AS total_posts,
    COUNT(p.id) FILTER (
        WHERE p.status = 'published'
    ) AS published_posts,
    ROUND(
        100.0 * COUNT(p.id) FILTER (
            WHERE p.status = 'published'
        ) / NULLIF(COUNT(p.id), 0),
        2
    ) AS published_rate
FROM users AS u
LEFT JOIN posts AS p
    ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY
    u.id,
    u.email
ORDER BY published_rate DESC NULLS LAST;


---Đếm posts theo tháng
SELECT
    DATE_TRUNC('month', p.created_at)::DATE AS month,
    COUNT(*) AS total_posts
FROM posts AS p
INNER JOIN users AS u
    ON p.user_id = u.id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
GROUP BY DATE_TRUNC('month', p.created_at)
ORDER BY month;



----So sánh số posts tháng hiện tại với tháng trước trong dữ liệu
WITH monthly_posts AS (
    SELECT
        DATE_TRUNC('month', p.created_at)::DATE AS month,
        COUNT(*) AS total_posts
    FROM posts AS p
    INNER JOIN users AS u
        ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY DATE_TRUNC('month', p.created_at)
)
SELECT
    month,
    total_posts,
    LAG(total_posts) OVER (
        ORDER BY month
    ) AS previous_month_posts,
    total_posts - LAG(total_posts) OVER (
        ORDER BY month
    ) AS difference
FROM monthly_posts
ORDER BY month;


---Tính tổng posts tích lũy theo thời gian
WITH daily_posts AS (
    SELECT
        p.created_at::DATE AS post_date,
        COUNT(*) AS total_posts
    FROM posts AS p
    INNER JOIN users AS u
        ON p.user_id = u.id
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY p.created_at::DATE
)
SELECT
    post_date,
    total_posts,
    SUM(total_posts) OVER (
        ORDER BY post_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_posts
FROM daily_posts
ORDER BY post_date;


----Tìm top 3 users có nhiều published posts nhất
WITH user_stats AS (
    SELECT
        u.id AS user_id,
        u.email,
        COUNT(p.id) AS total_published
    FROM users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
       AND p.status = 'published'
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    GROUP BY
        u.id,
        u.email
),
ranked_users AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY total_published DESC
        ) AS user_rank
    FROM user_stats
)
SELECT
    user_id,
    email,
    total_published,
    user_rank
FROM ranked_users
WHERE user_rank <= 3
ORDER BY user_rank, user_id;


---- Phân tích tỷ lệ user hoạt động và có published posts
WITH cohort_users AS (
    SELECT
        u.id,
        u.email,
        u.is_active
    FROM users AS u
    WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
),
user_activity AS (
    SELECT
        u.id AS user_id,
        u.is_active,
        COUNT(p.id) FILTER (
            WHERE p.status = 'published'
        ) AS published_posts
    FROM cohort_users AS u
    LEFT JOIN posts AS p
        ON u.id = p.user_id
    GROUP BY
        u.id,
        u.is_active
)
SELECT
    COUNT(*) AS total_users,
    COUNT(*) FILTER (
        WHERE is_active = TRUE
    ) AS active_users,
    COUNT(*) FILTER (
        WHERE published_posts > 0
    ) AS users_with_published_posts,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE published_posts > 0
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS publishing_user_rate
FROM user_activity;