--- Lấy 10 tài khoản analytics đang hoạt động có ID lớn nhất

SELECT id, role
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND is_active = TRUE
ORDER BY id DESC
LIMIT 10;

----Lấy 10 tài khoản analytics có role là analyst

SELECT id, role
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND role = 'analyst'
ORDER BY id DESC
LIMIT 10;

Cấp độ 4 – Nâng cao

---Lấy 10 tài khoản analytics mới nhất

SELECT id, role, created_at
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
ORDER BY created_at DESC, id DESC
LIMIT 10;

---Nếu nhiều tài khoản có cùng created_at, ID sẽ giúp xác định thứ tự tiếp theo.

--- Sử dụng WITH (CTE)

WITH analytics_users AS (
    SELECT id, role
    FROM users
    WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)
SELECT id, role
FROM analytics_users
ORDER BY id DESC
LIMIT 10;

---CTE giúp tách phần lọc dữ liệu và phần truy vấn kết quả thành hai bước rõ ràng.