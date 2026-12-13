select current_database() as database_name, current_user as database_user;

select table_name, column_name, data_type, is_nullable
from information_schema.columns
where table_schema = 'public' and table_name in ('users', 'posts')
order by table_name, ordinal_position;

select 
    (select count(*) from users where email like 'analytics\ user\ %@examoke.com' escape '\') as cohort_users,
    (select count(*) from posts p JOIN users u ON p.user_id = u.id 
    where u.email like 'analytics\_user\_%@examoke.com' escape '\') as cohort_posts;

-- Both counts may be zero if you haven't created any users or posts yet. If you have, the counts should be greater than zero.
