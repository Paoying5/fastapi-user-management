SELECT
    u.id,
    u.role,
    u.is_active
FROM users AS u
WHERE 
    u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    AND u.role = 'ADMIN'
ORDER BY 
    u.id DESC