-- Run the preview first. Review every row before running the delete block.
-- This targets only records created by the removed EduTrack test provisioner.

-- PREVIEW
select id, code, name
from public.institutions
where code like 'TEST-%'
   or name = 'EduTrack Test Institution';

select au.id, au.email
from auth.users au
where lower(au.email) like 'edutrack-%@example.com';

-- DELETE (run only after the preview is approved)
begin;

create temporary table test_institutions (id uuid primary key) on commit drop;
create temporary table test_auth_users (id uuid primary key) on commit drop;

insert into test_institutions (id)
select id
from public.institutions
where code like 'TEST-%'
   or name = 'EduTrack Test Institution';

insert into test_auth_users (id)
select au.id
from auth.users au
where lower(au.email) like 'edutrack-%@example.com'
   or exists (
     select 1
     from public.users u
     where u.id = au.id
       and u.institution_id in (select id from test_institutions)
   );

delete from public.user_roles
where institution_id in (select id from test_institutions)
   or user_id in (select id from test_auth_users);

delete from public.users
where institution_id in (select id from test_institutions)
   or id in (select id from test_auth_users);

delete from public.institutions
where id in (select id from test_institutions);

delete from auth.users
where id in (select id from test_auth_users);

commit;
