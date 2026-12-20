select 
    u.id, 
    u.is_active
from users u as u
where 
    u.email like 'analytics/_user/_%@example.com' escape '/' 
    and u.is_active = true

-- ============================================================ -- EXTENSION: Q005 ACTIVE USERS -- Learning path: Boolean Filter -> Data Analytics -- PostgreSQL | READ-ONLY -- ============================================================

-- ============================================================ -- 1. ACTIVE USERS WITH MULTIPLE CONDITIONS -- ============================================================ -- Lấy active users có role là analyst. -- Học: AND

SELECT u.id, u.role, u.is_active FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE AND u.role = 'analyst';

-- ============================================================ -- 2. ACTIVE USERS WITH OR CONDITION -- ============================================================ -- Lấy active users chưa đăng nhập hoặc có role analyst. -- Học: OR, AND, thứ tự ưu tiên điều kiện.

SELECT u.id, u.role, u.is_active, u.last_login_at FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE AND ( u.last_login_at IS NULL OR u.role = 'analyst' );

-- ============================================================ -- 3. EXCLUDE NULL VALUES -- ============================================================ -- Lấy active users đã từng đăng nhập. -- Học: IS NOT NULL

SELECT u.id, u.email, u.last_login_at FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE AND u.last_login_at IS NOT NULL;

-- ============================================================ -- 4. COUNT ACTIVE USERS -- ============================================================ -- Đếm tổng số active users. -- Học: COUNT()

SELECT COUNT(*) AS total_active_users FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE;

-- ============================================================ -- 5. ACTIVE RATE -- ============================================================ -- Tính tỷ lệ active users. -- Không tính trạng thái NULL vào mẫu số. -- Học: COUNT, CASE WHEN, NULLIF

SELECT COUNT() AS total_users, COUNT() FILTER ( WHERE u.is_active IS TRUE ) AS active_users, ROUND( COUNT() FILTER ( WHERE u.is_active IS TRUE ) * 100.0 / NULLIF(COUNT(), 0), 2 ) AS active_rate_percent FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS NOT NULL;

-- ============================================================ -- 6. GROUP ACTIVE USERS BY ROLE -- ============================================================ -- Thống kê active users theo role. -- Học: GROUP BY

SELECT u.role, COUNT(*) AS total_active_users FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE GROUP BY u.role ORDER BY total_active_users DESC;

-- ============================================================ -- 7. ACTIVE USERS BY SIGNUP MONTH -- ============================================================ -- Thống kê active users theo tháng đăng ký. -- Học: DATE_TRUNC, GROUP BY

SELECT DATE_TRUNC('month', u.created_at) AS signup_month, COUNT(*) AS total_active_users FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE GROUP BY DATE_TRUNC('month', u.created_at) ORDER BY signup_month;

-- ============================================================ -- 8. ACTIVE USERS WHO HAVE POSTS -- ============================================================ -- Tìm active users có ít nhất một bài viết. -- Học: EXISTS, correlated subquery

SELECT u.id, u.email, u.is_active FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE AND EXISTS ( SELECT 1 FROM posts AS p WHERE p.user_id = u.id );

-- ============================================================ -- 9. ACTIVE USERS WITHOUT POSTS -- ============================================================ -- Tìm active users chưa từng đăng bài. -- Học: NOT EXISTS

SELECT u.id, u.email, u.is_active FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE AND NOT EXISTS ( SELECT 1 FROM posts AS p WHERE p.user_id = u.id );

-- ============================================================ -- 10. COUNT POSTS OF EACH ACTIVE USER -- ============================================================ -- Đếm bài viết của từng active user. -- Bao gồm cả user chưa có bài viết. -- Học: LEFT JOIN, COUNT

SELECT u.id AS user_id, u.email, COUNT(p.id) AS total_posts FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.id WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE GROUP BY u.id, u.email ORDER BY total_posts DESC;

-- ============================================================ -- 11. ACTIVE USERS WITH HIGH POST ACTIVITY -- ============================================================ -- Chỉ lấy active users có từ 5 bài viết trở lên. -- Học: GROUP BY, HAVING

SELECT u.id AS user_id, u.email, COUNT(p.id) AS total_posts FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.id WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE GROUP BY u.id, u.email HAVING COUNT(p.id) >= 5 ORDER BY total_posts DESC;

-- ============================================================ -- 12. RANK ACTIVE USERS BY POST COUNT -- ============================================================ -- Xếp hạng active users theo số bài viết. -- Học: CTE, DENSE_RANK, Window Function

WITH active_user_posts AS ( SELECT u.id AS user_id, u.email, COUNT(p.id) AS total_posts FROM users AS u LEFT JOIN posts AS p ON p.user_id = u.id WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '' AND u.is_active IS TRUE GROUP BY u.id, u.email ) SELECT user_id, email, total_posts, DENSE_RANK() OVER ( ORDER BY total_posts DESC ) AS activity_rank FROM active_user_posts ORDER BY activity_rank, user_id;

-- ============================================================ -- 13. FINAL ANALYTICS REPORT -- ============================================================ -- Báo cáo tổng hợp trạng thái user. -- Phân biệt ACTIVE, INACTIVE và UNKNOWN. -- Học: CASE WHEN, COUNT FILTER, Aggregate

SELECT COUNT(*) AS total_users,

COUNT(*) FILTER (
    WHERE u.is_active IS TRUE
) AS active_users,

COUNT(*) FILTER (
    WHERE u.is_active IS FALSE
) AS inactive_users,

COUNT(*) FILTER (
    WHERE u.is_active IS NULL
) AS unknown_users,

ROUND(
    COUNT(*) FILTER (
        WHERE u.is_active IS TRUE
    ) * 100.0
    / NULLIF(
        COUNT(*) FILTER (
            WHERE u.is_active IS NOT NULL
        ),
        0
    ),
    2
) AS active_rate_percent


FROM users AS u WHERE u.email LIKE 'analytics_user_%@example.com' ESCAPE '';

-- ============================================================ -- END OF Q005 EXTENSION -- ============================================================