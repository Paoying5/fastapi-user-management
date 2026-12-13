select 
    u.id, 
    u.created_at
from users as u
where u.email like 'analytics\_user\_%@example.com' ESCAPE '\'
order by
    u.id asc
limit 10;

---- Lấy ID và ngày tạo ----
select id, created_at
from users;

---- lấy người dùng có ID lớn hơn 100 ----
select id, created_at
from users
where id > 100;

--- lấy người dùng có id nhỏ hơn 100 ----
select id, created_at
from users
where id < 100;

--- lấy người dùng đang hoạt động ----
select id, created_at
from users
where is_active = true;

--- sắp xếp id tăng dần ----
select id, created_at
from users
order by id asc;

--- sắp xếp id giảm dần ----
select id, created_at
from users
order by id desc;

--- lấy 5 người có id nhỏ nhất ----
select id, created_at
from users
order by id asc
limit 5;

--- lấy 10 người có id lớn nhất ----
select id, created_at
from users
order by id desc
limit 10;

--- lọc cohort analytics users ----
select id, created_at
from users
where email like 'analytics\_user\_%@example.com' ESCAPE '\';

---- lấy 10 tài khoản analytics có id nhỏ nhất ----
select id, created_at
from users
where email like 'analytics\_user\_%@example.com' ESCAPE '\'
order by id asc
limit 10;

----Lấy 10 tài khoản analytics đang hoạt động----------

SELECT id, created_at
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND is_active = TRUE
ORDER BY id ASC
LIMIT 10;
----Lấy 10 tài khoản analytics được tạo gần đây nhất-------

SELECT id, created_at
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
ORDER BY created_at DESC, id DESC
LIMIT 10;

-------Giải thích:

-------created_at DESC: Tài khoản mới nhất trước.
-------id DESC: Nếu cùng thời gian tạo thì ID lớn hơn trước.

-------Lấy 10 tài khoản analytics cũ nhất


SELECT id, created_at
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
ORDER BY created_at ASC, id ASC
LIMIT 10;

-------Lấy 10 tài khoản analytics có ID nhỏ nhất bằng CTE-------

WITH analytics_users AS (
    SELECT id, created_at
    FROM users
    WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
)

SELECT id, created_at
FROM analytics_users
ORDER BY id ASC
LIMIT 10;