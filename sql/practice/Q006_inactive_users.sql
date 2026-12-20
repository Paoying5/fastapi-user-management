-- SQL CHALLENGE Q006 | INACTIVE USERS

SELECT
    u.id,
    u.role,
    u.is_active
FROM users AS u
WHERE
    u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    AND u.is_active IS FALSE
LIMIT 10;




-- ============================================================ -- Q006 EXTENSION | INACTIVE USERS ANALYTICS -- PostgreSQL | READ-ONLY -- ============================================================

-- 1. Lấy 10 inactive users mới được tạo gần đây nhất. -- Học: ORDER BY, LIMIT

SELECT u.id, u.role, u.is_active, u.created_at FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE ORDER BY u.created_at DESC NULLS LAST, u.id LIMIT 10;

-- 2. Tìm inactive users đã từng đăng nhập. -- Học: IS NOT NULL

SELECT u.id, u.role, u.is_active, u.last_login_at FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE AND u.last_login_at IS NOT NULL;

-- 3. Tìm inactive users chưa từng đăng nhập. -- Học: IS NULL

SELECT u.id, u.role, u.is_active, u.last_login_at FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE AND u.last_login_at IS NULL;

-- 4. Đếm tổng số inactive users. -- Học: COUNT

SELECT COUNT(*) AS total_inactive_users FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE;

-- 5. Thống kê inactive users theo role. -- Học: GROUP BY

SELECT u.role, COUNT(*) AS total_inactive_users FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE GROUP BY u.role ORDER BY total_inactive_users DESC;

-- 6. Tìm inactive users có ít nhất một bài viết. -- Lưu ý: Inactive account không đồng nghĩa với không có bài viết. -- Học: EXISTS

SELECT u.id, u.role, u.is_active FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE AND EXISTS ( SELECT 1 FROM posts AS p WHERE p.user_id = u.id );

-- 7. Tìm inactive users chưa từng đăng bài. -- Học: NOT EXISTS

SELECT u.id, u.role, u.is_active FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE AND NOT EXISTS ( SELECT 1 FROM posts AS p WHERE p.user_id = u.id );

-- 8. Đếm số bài viết của từng inactive user. -- Bao gồm cả user không có bài viết. -- Học: LEFT JOIN, COUNT

SELECT u.id AS user_id, u.role, COUNT(p.id) AS total_posts FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.id WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE GROUP BY u.id, u.role ORDER BY total_posts DESC;

-- 9. Tìm inactive users có từ 5 bài viết trở lên. -- Học: HAVING

SELECT u.id AS user_id, u.role, COUNT(p.id) AS total_posts FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.id WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS FALSE GROUP BY u.id, u.role HAVING COUNT(p.id) >= 5 ORDER BY total_posts DESC;

-- 10. Báo cáo tổng hợp trạng thái tài khoản. -- Học: COUNT FILTER, Aggregate

SELECT COUNT(*) AS total_users,

COUNT(*) FILTER (
    WHERE u.is_active IS TRUE
) AS active_users,

COUNT(*) FILTER (
    WHERE u.is_active IS FALSE
) AS inactive_users,

COUNT(*) FILTER (
    WHERE u.is_active IS NULL
) AS unknown_users


FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '';

-- ============================================================ -- END Q006 EXTENSION -- ============================================================