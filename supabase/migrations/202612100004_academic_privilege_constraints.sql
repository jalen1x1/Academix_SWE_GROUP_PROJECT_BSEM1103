alter table public.students
  add column if not exists department_id uuid references public.departments(id);

update public.students s
set department_id = p.department_id
from public.programmes p
where s.programme_id = p.id
  and s.department_id is null;

alter table public.students
  alter column department_id set not null;

create or replace function public.validate_student_academic_assignment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1
    from public.programmes p
    where p.id = new.programme_id
      and p.institution_id = new.institution_id
      and p.department_id = new.department_id
  ) then
    raise exception 'The student programme must belong to the selected department.';
  end;

  if not exists (
    select 1
    from public.departments d
    where d.id = new.department_id
      and d.institution_id = new.institution_id
  ) then
    raise exception 'The student department must belong to the institution.';
  end;

  return new;
end;
$$;

drop trigger if exists trg_validate_student_academic_assignment on public.students;
create trigger trg_validate_student_academic_assignment
  before insert or update of institution_id, department_id, programme_id
  on public.students
  for each row execute function public.validate_student_academic_assignment();

create or replace function public.validate_lecturer_department()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.department_id is null then
    raise exception 'A lecturer must belong to one department.';
  end;

  if not exists (
    select 1
    from public.departments d
    where d.id = new.department_id
      and d.institution_id = new.institution_id
  ) then
    raise exception 'The lecturer department must belong to the institution.';
  end;

  return new;
end;
$$;

drop trigger if exists trg_validate_lecturer_department on public.lecturers;
create trigger trg_validate_lecturer_department
  before insert or update of institution_id, department_id
  on public.lecturers
  for each row execute function public.validate_lecturer_department();

create or replace function public.validate_course_registration_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
begin
  if new.status <> 'registered' then
    return new;
  end;

  select count(*)
  into v_count
  from public.course_registrations
  where student_id = new.student_id
    and session_id = new.session_id
    and semester_id = new.semester_id
    and status = 'registered'
    and id is distinct from new.id;

  if v_count >= 6 then
    raise exception 'A student may register for at most 6 courses in each semester.';
  end;

  return new;
end;
$$;

drop trigger if exists trg_validate_course_registration_limit on public.course_registrations;
create trigger trg_validate_course_registration_limit
  before insert or update of student_id, session_id, semester_id, status
  on public.course_registrations
  for each row execute function public.validate_course_registration_limit();

create or replace function public.validate_lecturer_assignment()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_active then
    if exists (
      select 1
      from public.lecturer_assignments la
      where la.lecturer_id = new.lecturer_id
        and la.session_id = new.session_id
        and la.semester_id = new.semester_id
        and la.is_active
        and la.id is distinct from new.id
    ) then
      raise exception 'A lecturer may be assigned to only one course per semester.';
    end;

    if exists (
      select 1
      from public.lecturer_assignments la
      where la.course_id = new.course_id
        and la.session_id = new.session_id
        and la.semester_id = new.semester_id
        and la.is_active
        and la.id is distinct from new.id
    ) then
      raise exception 'A course may have only one lecturer per semester.';
    end;

    if not exists (
      select 1
      from public.lecturers l
      join public.courses c on c.id = new.course_id
      where l.id = new.lecturer_id
        and l.institution_id = new.institution_id
        and c.institution_id = new.institution_id
        and l.department_id = c.department_id
    ) then
      raise exception 'The lecturer and course must belong to the same department.';
    end;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_validate_lecturer_assignment on public.lecturer_assignments;
create trigger trg_validate_lecturer_assignment
  before insert or update of lecturer_id, course_id, session_id, semester_id, institution_id, is_active
  on public.lecturer_assignments
  for each row execute function public.validate_lecturer_assignment();

create or replace function public.has_role(required_role text, institution uuid default public.current_institution_id())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.roles r on r.id = ur.role_id
    where ur.user_id = auth.uid()
      and ur.is_active
      and (
        r.name = required_role
        or (required_role = 'examination_officer' and r.name = 'system_administrator')
      )
      and ur.institution_id = institution
  );
$$;

delete from public.roles
where name = 'examination_officer';
