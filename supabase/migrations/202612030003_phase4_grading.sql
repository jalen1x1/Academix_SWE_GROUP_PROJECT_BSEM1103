create table if not exists public.assessment_scores (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  assessment_id uuid not null references public.assessments(id) on delete cascade,
  registration_id uuid not null references public.course_registrations(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  score numeric(9,2),
  status text not null default 'missing',
  entered_by uuid references auth.users(id),
  entered_at timestamptz,
  updated_at timestamptz not null default now(),
  unique(assessment_id, registration_id),
  check (status in ('missing', 'numerical', 'dna', 'dns')),
  check ((status = 'numerical' and score is not null) or (status <> 'numerical' and score is null)),
  check (score is null or score >= 0)
);

create table if not exists public.grading_policies (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  name text not null,
  gpa_scale numeric(5,2) not null check (gpa_scale > 0),
  rounding_policy text not null default 'two_decimal_places',
  dna_treatment text not null default 'exclude',
  dns_treatment text not null default 'exclude',
  retake_policy text not null default 'latest_attempt',
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  unique(institution_id, name)
);

create unique index if not exists uq_one_active_grading_policy
  on public.grading_policies(institution_id)
  where is_active;

create table if not exists public.grading_policy_versions (
  id uuid primary key default gen_random_uuid(),
  policy_id uuid not null references public.grading_policies(id) on delete cascade,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  version_number integer not null check (version_number > 0),
  policy_snapshot jsonb not null,
  effective_from timestamptz not null default now(),
  effective_to timestamptz,
  created_at timestamptz not null default now(),
  unique(policy_id, version_number),
  check (effective_to is null or effective_to >= effective_from)
);

create table if not exists public.grade_boundaries (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  policy_version_id uuid not null references public.grading_policy_versions(id) on delete cascade,
  minimum_percentage numeric(5,2) not null check (minimum_percentage >= 0 and minimum_percentage <= 100),
  maximum_percentage numeric(5,2) not null check (maximum_percentage >= 0 and maximum_percentage <= 100),
  letter_grade text not null,
  grade_point numeric(5,2) not null check (grade_point >= 0),
  is_pass boolean not null default true,
  check (maximum_percentage >= minimum_percentage),
  check (letter_grade in ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'F')),
  unique(policy_version_id, letter_grade)
);

create table if not exists public.result_submissions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  lecturer_id uuid not null references public.lecturers(id),
  grading_policy_version_id uuid references public.grading_policy_versions(id),
  status text not null default 'draft',
  submitted_at timestamptz,
  submitted_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(course_id, session_id, semester_id),
  check (status in ('draft', 'submitted', 'under_review', 'rejected', 'approved', 'published', 'archived'))
);

create or replace function public.validate_assessment_weights()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
declare
  total_weight numeric;
begin
  select coalesce(sum(weight_percentage), 0)
  into total_weight
  from public.assessments
  where course_id = coalesce(new.course_id, old.course_id)
    and session_id = coalesce(new.session_id, old.session_id)
    and semester_id = coalesce(new.semester_id, old.semester_id)
    and status <> 'archived';

  if abs(total_weight - 100) > 0.001 then
    raise exception 'Assessment weights must equal 100 percent. Current total: %', total_weight;
  end;
  return coalesce(new, old);
end;
$$;

create or replace function public.validate_assessment_weight_on_submission()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
declare
  total_weight numeric;
  missing_count integer;
begin
  if new.status <> 'draft' then
    select coalesce(sum(weight_percentage), 0)
    into total_weight
    from public.assessments
    where course_id = new.course_id
      and session_id = new.session_id
      and semester_id = new.semester_id
      and status <> 'archived';

    if abs(total_weight - 100) > 0.001 then
      raise exception 'Assessment weights must equal 100 percent before submission.';
    end;

    select count(*)
    into missing_count
    from public.course_registrations cr
    cross join public.assessments a
    left join public.assessment_scores ass
      on ass.registration_id = cr.id
     and ass.assessment_id = a.id
    where cr.course_id = new.course_id
      and cr.session_id = new.session_id
      and cr.semester_id = new.semester_id
      and cr.status = 'registered'
      and a.status <> 'archived'
      and (ass.id is null or ass.status = 'missing');

    if missing_count > 0 then
      raise exception 'Missing assessment scores prevent submission.';
    end;
  end;
  return new;
end;
$$;

create trigger trg_validate_result_submission
  before update on public.result_submissions
  for each row execute function public.validate_assessment_weight_on_submission();

alter table public.assessment_scores enable row level security;
alter table public.grading_policies enable row level security;
alter table public.grading_policy_versions enable row level security;
alter table public.grade_boundaries enable row level security;
alter table public.result_submissions enable row level security;

create policy score_assigned_lecturer on public.assessment_scores for all using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator', institution_id)
    or public.is_assigned_lecturer(
      (select course_id from public.assessments where id = assessment_scores.assessment_id),
      (select session_id from public.assessments where id = assessment_scores.assessment_id),
      (select semester_id from public.assessments where id = assessment_scores.assessment_id)
    )
  )
) with check (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator', institution_id)
    or public.is_assigned_lecturer(
      (select course_id from public.assessments where id = assessment_scores.assessment_id),
      (select session_id from public.assessments where id = assessment_scores.assessment_id),
      (select semester_id from public.assessments where id = assessment_scores.assessment_id)
    )
  )
);

create policy grading_policy_read on public.grading_policies for select using (
  institution_id = public.current_institution_id()
);
create policy grading_policy_admin on public.grading_policies for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy grading_version_read on public.grading_policy_versions for select using (
  institution_id = public.current_institution_id()
);
create policy grading_version_admin on public.grading_policy_versions for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy grade_boundary_read on public.grade_boundaries for select using (
  institution_id = public.current_institution_id()
);
create policy grade_boundary_admin on public.grade_boundaries for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy submission_access on public.result_submissions for all using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator', institution_id)
    or public.has_role('examination_officer', institution_id)
    or exists (
      select 1 from public.lecturers l
      where l.id = result_submissions.lecturer_id
        and l.user_id = auth.uid()
    )
  )
) with check (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator', institution_id)
    or public.has_role('examination_officer', institution_id)
    or exists (
      select 1 from public.lecturers l
      where l.id = result_submissions.lecturer_id
        and l.user_id = auth.uid()
    )
  )
);
