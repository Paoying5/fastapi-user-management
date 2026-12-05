---Hiển thị bài viết cùng thông tin tác giả
SELECT
    posts.id AS post_id,
    posts.title AS post_title,
    users.id AS author_id,
    users.name AS author_name,
    users.email AS author_email
FROM posts
INNER JOIN users
    ON posts.user_id = users.id
ORDER BY post_id ASC
LIMIT 30;

--Đếm số bài viết của từng người dùng
SELECT
    users.id AS user_id,
    users.name,
    COUNT(posts.id) AS total_posts
FROM users
LEFT JOIN posts
    ON users.id = posts.user_id
GROUP BY users.id, users.name
ORDER BY total_posts DESC, user_id ASC
LIMIT 30;

---Tìm người dùng chưa có bài viết
SELECT
    users.id,
    users.name,
    users.email
FROM users
LEFT JOIN posts
    ON users.id = posts.user_id
WHERE posts.id IS NULL
ORDER BY users.id ASC
LIMIT 30;

--- Người dùng có ít nhất 3 bài viết đã xuất bản
SELECT
    users.id AS user_id,
    users.name,
    COUNT(posts.id) AS published_posts
FROM users
INNER JOIN posts
    ON users.id = posts.user_id
WHERE posts.status = 'published'
GROUP BY users.id, users.name
HAVING COUNT(posts.id) >= 3
ORDER BY published_posts DESC, user_id ASC;

--- Đếm bài viết theo vai trò và trạng thái
SELECT
    users.role,
    posts.status,
    COUNT(posts.id) AS total_posts
FROM users
INNER JOIN posts
    ON users.id = posts.user_id
GROUP BY users.role, posts.status
ORDER BY users.role ASC, total_posts DESC;

--- Tính trung bình số bài viết theo vai trò
SELECT
    role,
    COUNT(*) AS total_users,
    ROUND(AVG(user_posts), 2) AS average_posts_per_user
FROM (
    SELECT
        users.id,
        users.role,
        COUNT(posts.id) AS user_posts
    FROM users
    LEFT JOIN posts
        ON users.id = posts.user_id
    GROUP BY users.id, users.role
) AS user_statistics
GROUP BY role
ORDER BY average_posts_per_user DESC;



-- Danh sách số bài viết của từng user
SELECT
    users.id,
    users.role,
    COUNT(posts.id) AS user_posts
FROM users
LEFT JOIN posts
    ON users.id = posts.user_id
GROUP BY
    users.id,
    users.role;


-- Trung bình số bài viết theo role
SELECT
    role,
    COUNT(*) AS total_users,
    ROUND(
        AVG(user_posts),
        2
    ) AS average_posts_per_user
FROM (
    SELECT
        users.id,
        users.role,
        COUNT(posts.id) AS user_posts
    FROM users
    LEFT JOIN posts
        ON users.id = posts.user_id
    GROUP BY
        users.id,
        users.role
) AS user_statistics
GROUP BY role
ORDER BY average_posts_per_user DESC;
