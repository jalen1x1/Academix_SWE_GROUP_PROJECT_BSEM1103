create extension if not exists pgcrypto;

create table if not exists public.institutions (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text not null unique,
  logo_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.roles (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  created_at timestamptz not null default now()
);

insert into public.roles (name, description) values
  ('system_administrator', 'Manages the institution platform'),
  ('examination_officer', 'Reviews and publishes academic results'),
  ('lecturer', 'Manages assigned courses and draft results'),
  ('student', 'Views personal academic records')
on conflict (name) do nothing;

create table if not exists public.permissions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role_id uuid not null references public.roles(id) on delete cascade,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  granted_by uuid references auth.users(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (user_id, role_id, institution_id)
);
create index if not exists idx_user_roles_user on public.user_roles(user_id, is_active);

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  institution_id uuid references public.institutions(id),
  identifier text,
  display_name text,
  email text,
  phone text,
  photo_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, identifier)
);

create table if not exists public.faculties (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  code text not null,
  name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, code)
);

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  faculty_id uuid not null references public.faculties(id) on delete cascade,
  code text not null,
  name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, code)
);

create table if not exists public.programmes (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  department_id uuid not null references public.departments(id) on delete cascade,
  code text not null,
  name text not null,
  duration_years integer check (duration_years is null or duration_years > 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, code)
);

create table if not exists public.academic_levels (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  name text not null,
  sort_order integer not null,
  unique(institution_id, name),
  unique(institution_id, sort_order)
);

create table if not exists public.academic_sessions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  name text not null,
  starts_on date,
  ends_on date,
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  unique(institution_id, name),
  check (starts_on is null or ends_on is null or ends_on >= starts_on)
);

create unique index if not exists uq_one_active_session_per_institution
  on public.academic_sessions(institution_id)
  where is_active;

create table if not exists public.semesters (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  name text not null,
  sort_order integer not null,
  is_active boolean not null default false,
  unique(institution_id, name),
  unique(institution_id, sort_order)
);

create table if not exists public.academic_calendar (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  name text not null,
  starts_at timestamptz,
  ends_at timestamptz,
  event_type text not null,
  unique(session_id, semester_id, name),
  check (starts_at is null or ends_at is null or ends_at >= starts_at)
);

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  student_id text not null,
  first_name text not null,
  last_name text not null,
  email text,
  phone text,
  photo_url text,
  programme_id uuid not null references public.programmes(id),
  admission_year integer not null,
  level_id uuid references public.academic_levels(id),
  status text not null default 'active',
  registration_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, student_id),
  unique(user_id),
  check (status in ('active', 'suspended', 'graduated', 'withdrawn', 'deferred'))
);

create table if not exists public.lecturers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  staff_id text not null,
  first_name text not null,
  last_name text not null,
  email text,
  department_id uuid references public.departments(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, staff_id),
  unique(user_id)
);

create table if not exists public.examination_officers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  staff_id text not null,
  first_name text not null,
  last_name text not null,
  email text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(institution_id, staff_id),
  unique(user_id)
);

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  department_id uuid not null references public.departments(id),
  programme_id uuid references public.programmes(id),
  level_id uuid references public.academic_levels(id),
  semester_id uuid references public.semesters(id),
  code text not null,
  title text not null,
  description text,
  credit_units numeric(5,2) not null check (credit_units > 0),
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(institution_id, code),
  check (status in ('active', 'inactive', 'archived'))
);

create table if not exists public.course_prerequisites (
  course_id uuid not null references public.courses(id) on delete cascade,
  prerequisite_course_id uuid not null references public.courses(id) on delete cascade,
  primary key (course_id, prerequisite_course_id),
  check (course_id <> prerequisite_course_id)
);

create table if not exists public.lecturer_assignments (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  lecturer_id uuid not null references public.lecturers(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  is_active boolean not null default true,
  assigned_at timestamptz not null default now(),
  unique(course_id, session_id, semester_id, lecturer_id)
);

create table if not exists public.course_registrations (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  status text not null default 'registered',
  registered_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  unique(student_id, course_id, session_id, semester_id),
  check (status in ('registered', 'withdrawn', 'completed'))
);

create table if not exists public.assessments (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  name text not null,
  assessment_type text not null,
  maximum_score numeric(9,2) not null check (maximum_score > 0),
  weight_percentage numeric(5,2) not null check (weight_percentage >= 0 and weight_percentage <= 100),
  assessment_date date,
  status text not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (assessment_type in ('test', 'assignment', 'project', 'final_examination', 'practical', 'quiz', 'other')),
  check (status in ('draft', 'active', 'closed', 'archived')),
  unique(course_id, session_id, semester_id, name)
);

create or replace function public.current_institution_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select institution_id
  from public.users
  where id = auth.uid()
  limit 1;
$$;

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
      and r.name = required_role
      and ur.institution_id = institution
  );
$$;

create or replace function public.is_assigned_lecturer(course uuid, session uuid, semester uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.lecturer_assignments la
    join public.lecturers l on l.id = la.lecturer_id
    where l.user_id = auth.uid()
      and la.course_id = course
      and la.session_id = session
      and la.semester_id = semester
      and la.is_active
  );
$$;

alter table public.institutions enable row level security;
alter table public.users enable row level security;
alter table public.roles enable row level security;
alter table public.permissions enable row level security;
alter table public.user_roles enable row level security;
alter table public.faculties enable row level security;
alter table public.departments enable row level security;
alter table public.programmes enable row level security;
alter table public.academic_levels enable row level security;
alter table public.academic_sessions enable row level security;
alter table public.semesters enable row level security;
alter table public.academic_calendar enable row level security;
alter table public.students enable row level security;
alter table public.lecturers enable row level security;
alter table public.examination_officers enable row level security;
alter table public.courses enable row level security;
alter table public.course_prerequisites enable row level security;
alter table public.lecturer_assignments enable row level security;
alter table public.course_registrations enable row level security;
alter table public.assessments enable row level security;

create policy institutions_read on public.institutions for select using (
  id = public.current_institution_id()
);

create policy users_own_profile on public.users for select using (
  id = auth.uid() or institution_id = public.current_institution_id()
);

create policy roles_read on public.roles for select using (auth.role() = 'authenticated');
create policy permissions_read on public.permissions for select using (auth.role() = 'authenticated');

create policy user_roles_own on public.user_roles for select using (
  user_id = auth.uid() or public.has_role('system_administrator')
);

create policy academic_structure_read on public.faculties for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.departments for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.programmes for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.academic_levels for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.academic_sessions for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.semesters for select using (
  institution_id = public.current_institution_id()
);
create policy academic_structure_read on public.academic_calendar for select using (
  institution_id = public.current_institution_id()
);

create policy students_own_record on public.students for select using (
  user_id = auth.uid()
  or public.has_role('system_administrator')
  or public.has_role('examination_officer')
  or (public.has_role('lecturer') and exists (
    select 1
    from public.course_registrations cr
    join public.lecturer_assignments la on la.course_id = cr.course_id
      and la.session_id = cr.session_id
      and la.semester_id = cr.semester_id
    join public.lecturers l on l.id = la.lecturer_id
    where cr.student_id = students.id
      and l.user_id = auth.uid()
      and la.is_active
  ))
);

create policy lecturer_profile_own on public.lecturers for select using (
  user_id = auth.uid()
  or public.has_role('system_administrator')
  or public.has_role('examination_officer')
);

create policy officer_profile_own on public.examination_officers for select using (
  user_id = auth.uid() or public.has_role('system_administrator')
);

create policy courses_read on public.courses for select using (
  institution_id = public.current_institution_id()
);

create policy prerequisites_read on public.course_prerequisites for select using (
  exists (
    select 1 from public.courses c
    where c.id = course_prerequisites.course_id
      and c.institution_id = public.current_institution_id()
  )
);

create policy assignments_read on public.lecturer_assignments for select using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator')
    or public.has_role('examination_officer')
    or exists (
      select 1 from public.lecturers l
      where l.id = lecturer_assignments.lecturer_id
        and l.user_id = auth.uid()
    )
  )
);

create policy registrations_read on public.course_registrations for select using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator')
    or public.has_role('examination_officer')
    or exists (
      select 1 from public.students s
      where s.id = course_registrations.student_id
        and s.user_id = auth.uid()
    )
    or public.is_assigned_lecturer(course_id, session_id, semester_id)
  )
);

create policy assessments_read on public.assessments for select using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator')
    or public.has_role('examination_officer')
    or public.is_assigned_lecturer(course_id, session_id, semester_id)
  )
);

create policy faculty_admin_write on public.faculties for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy department_admin_write on public.departments for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy programme_admin_write on public.programmes for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy course_admin_write on public.courses for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy assignment_admin_write on public.lecturer_assignments for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy registration_admin_write on public.course_registrations for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy assessment_lecturer_write on public.assessments for all using (
  public.has_role('system_administrator', institution_id)
  or public.is_assigned_lecturer(course_id, session_id, semester_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.is_assigned_lecturer(course_id, session_id, semester_id)
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_institutions_updated before update on public.institutions
for each row execute function public.set_updated_at();
create trigger trg_users_updated before update on public.users
for each row execute function public.set_updated_at();
create trigger trg_faculties_updated before update on public.faculties
for each row execute function public.set_updated_at();
create trigger trg_departments_updated before update on public.departments
for each row execute function public.set_updated_at();
create trigger trg_programmes_updated before update on public.programmes
for each row execute function public.set_updated_at();
create trigger trg_students_updated before update on public.students
for each row execute function public.set_updated_at();
create trigger trg_lecturers_updated before update on public.lecturers
for each row execute function public.set_updated_at();
create trigger trg_courses_updated before update on public.courses
for each row execute function public.set_updated_at();
create trigger trg_assessments_updated before update on public.assessments
for each row execute function public.set_updated_at();
