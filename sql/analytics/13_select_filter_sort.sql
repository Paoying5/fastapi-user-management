--- A: latest five analytics users, stable tie-break by id
select id, role, is_active, created_at
from users
where email like 'analytics\_user\%@examoke.com' escape '\'
order by created_at desc, id desc
limit 5;

--- B: active admins inside this cohort, stable tie-break by id
select id, role, created_at
from users
where email like 'analytics\_user\%@examoke.com' escape '\'
    and role = 'admin' and is_active = true
order by id asc
limit 10;

--- C: latest published posts in cohort 
select p.id as post_id, p.user_id, p.status, p.created_at
FROM posts p JOIN users u ON u.id = p.user_id
WHERE u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND p.status = 'published'
ORDER BY p.created_at DESC, p.id DESC
LIMIT 10;

-- Example D: check NULL timestamps (never compare with '= NULL').
SELECT id, role, last_login_at
FROM users
WHERE email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
  AND last_login_at IS NULL
ORDER BY id
LIMIT 10;