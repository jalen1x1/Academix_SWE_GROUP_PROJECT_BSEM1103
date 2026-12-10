alter table public.students
  add column if not exists department_id uuid references public.departments(id);

update public.students s
set department_id = p.department_id
from public.programmes p
where s.programme_id = p.id
  and s.department_id is null;

alter table public.students
  alter column department_id set not null;
