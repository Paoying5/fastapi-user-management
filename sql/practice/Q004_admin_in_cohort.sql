-- Admin trong cohort

SELECT
    u.id,
    u.role
FROM users AS u
WHERE
    u.email LIKE 'analytics\_user\_%@example.com' ESCAPE '\'
    AND u.role = 'admin'
ORDER BY
    u.id ASC;


-- STEP 1: Define analytics cohort
WITH analytics_cohort AS (
    SELECT
        u.id,
        u.role,
        u.email,
        u.is_active,
        u.created_at,
        u.last_login_at
    FROM users AS u
    WHERE
        u.email IS NOT NULL
        AND u.email LIKE
            'analytics\_user\_%@example.com'
            ESCAPE '\'
),

-- STEP 2: Filter admin accounts
admin_users AS (
    SELECT
        ac.id,
        ac.role,
        ac.email,
        ac.is_active,
        ac.created_at,
        ac.last_login_at
    FROM analytics_cohort AS ac
    WHERE
        ac.role = 'admin'
),

-- STEP 3: Add account classification
classified_admins AS (
    SELECT
        au.id,
        au.role,
        au.is_active,
        au.created_at,
        au.last_login_at,

        CASE
            WHEN au.is_active IS TRUE
                THEN 'Active'
            WHEN au.is_active IS FALSE
                THEN 'Inactive'
            ELSE 'Unknown'
        END AS account_status,

        CASE
            WHEN au.last_login_at IS NULL
                THEN 'Never logged in'
            ELSE 'Has login history'
        END AS login_status

    FROM admin_users AS au
),

-- STEP 4: Calculate statistics
admin_statistics AS (
    SELECT
        COUNT(*) AS total_admins,

        COUNT(*) FILTER (
            WHERE is_active IS TRUE
        ) AS active_admins,

        COUNT(*) FILTER (
            WHERE is_active IS FALSE
        ) AS inactive_admins,

        COUNT(*) FILTER (
            WHERE last_login_at IS NULL
        ) AS never_logged_in

    FROM classified_admins
)

-- STEP 5: Final output
SELECT
    ca.id,
    ca.role,
    ca.account_status,
    ca.login_status,

    s.total_admins,
    s.active_admins,
    s.inactive_admins,
    s.never_logged_in

FROM classified_admins AS ca
CROSS JOIN admin_statistics AS s

ORDER BY
    ca.id ASC;
