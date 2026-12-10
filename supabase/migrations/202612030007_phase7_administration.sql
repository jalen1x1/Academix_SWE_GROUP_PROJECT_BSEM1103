create table if not exists public.at_risk_rules (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  name text not null,
  indicator text not null,
  threshold numeric(9,2) not null,
  risk_level text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique(institution_id, name),
  check (indicator in ('declining_gpa', 'failed_course_count', 'missing_assessment_count', 'dna_dns_count', 'low_assessment_percentage', 'incomplete_record_count')),
  check (risk_level in ('low', 'medium', 'high', 'critical'))
);

create table if not exists public.at_risk_flags (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  rule_id uuid references public.at_risk_rules(id) on delete set null,
  risk_level text not null,
  reason text not null,
  evidence jsonb not null default '{}'::jsonb,
  status text not null default 'open',
  identified_at timestamptz not null default now(),
  resolved_at timestamptz,
  check (risk_level in ('low', 'medium', 'high', 'critical')),
  check (status in ('open', 'monitoring', 'resolved')),
  check (btrim(reason) <> '')
);

create table if not exists public.degree_requirements (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  programme_id uuid not null references public.programmes(id) on delete cascade,
  name text not null,
  requirement_type text not null,
  required_credit_units numeric(7,2) not null check (required_credit_units >= 0),
  minimum_cgpa numeric(5,2),
  required_course_ids uuid[] not null default '{}'::uuid[],
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  check (requirement_type in ('core', 'elective', 'general', 'minimum_cgpa', 'total'))
);

create table if not exists public.saved_views (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  view_type text not null,
  configuration jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique(institution_id, owner_id, name)
);

create table if not exists public.generated_reports (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  requested_by uuid not null references auth.users(id),
  report_type text not null,
  configuration jsonb not null default '{}'::jsonb,
  output_format text not null,
  status text not null default 'pending',
  storage_path text,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  check (output_format in ('pdf', 'csv', 'xlsx')),
  check (status in ('pending', 'processing', 'completed', 'failed'))
);

create index if not exists idx_at_risk_flags_student on public.at_risk_flags(student_id, status, identified_at desc);
create index if not exists idx_degree_requirements_programme on public.degree_requirements(programme_id, is_active);
create index if not exists idx_generated_reports_institution on public.generated_reports(institution_id, created_at desc);

alter table public.at_risk_rules enable row level security;
alter table public.at_risk_flags enable row level security;
alter table public.degree_requirements enable row level security;
alter table public.saved_views enable row level security;
alter table public.generated_reports enable row level security;

create policy at_risk_rules_admin on public.at_risk_rules for all using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy at_risk_flags_admin on public.at_risk_flags for all using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy degree_requirements_read on public.degree_requirements for select using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy degree_requirements_admin on public.degree_requirements for all using (
  public.has_role('system_administrator', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
);

create policy saved_views_own on public.saved_views for all using (
  owner_id = auth.uid()
) with check (
  owner_id = auth.uid()
);

create policy generated_reports_admin on public.generated_reports for all using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create or replace view public.administrator_academic_metrics as
select
  i.id as institution_id,
  (select count(*) from public.students s where s.institution_id = i.id) as student_count,
  (select count(*) from public.lecturers l where l.institution_id = i.id and l.is_active) as active_lecturer_count,
  (select count(*) from public.examination_officers eo where eo.institution_id = i.id and eo.is_active) as active_officer_count,
  (select count(*) from public.courses c where c.institution_id = i.id) as course_count,
  (select count(*) from public.faculties f where f.institution_id = i.id) as faculty_count,
  (select count(*) from public.departments d where d.institution_id = i.id) as department_count,
  (select count(*) from public.result_submissions rs where rs.institution_id = i.id and rs.status = 'submitted') as submitted_count,
  (select count(*) from public.result_submissions rs where rs.institution_id = i.id and rs.status = 'under_review') as awaiting_review_count,
  (select count(*) from public.result_submissions rs where rs.institution_id = i.id and rs.status = 'rejected') as rejected_count,
  (select count(*) from public.result_submissions rs where rs.institution_id = i.id and rs.status = 'approved') as approved_count,
  (select count(*) from public.result_submissions rs where rs.institution_id = i.id and rs.status = 'published') as published_count
from public.institutions i;

alter view public.administrator_academic_metrics set (security_invoker = true);

create or replace function public.identify_at_risk_students()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer := 0;
begin
  if not public.has_role('system_administrator')
     and not public.has_role('examination_officer') then
    raise exception 'At-risk monitoring permission required.';
  end;

  insert into public.at_risk_flags (
    institution_id, student_id, rule_id, risk_level, reason, evidence
  )
  select
    s.institution_id,
    s.id,
    r.id,
    r.risk_level,
    r.name,
    jsonb_build_object(
      'indicator', r.indicator,
      'threshold', r.threshold,
      'generated_at', now()
    )
  from public.students s
  join public.at_risk_rules r on r.institution_id = s.institution_id
  where r.is_active
    and (
      (r.indicator = 'failed_course_count' and (
        select count(*)
        from public.results rr
        where rr.student_id = s.id
          and rr.is_published
          and rr.letter_grade = 'F'
      ) >= r.threshold)
      or (r.indicator = 'missing_assessment_count' and (
        select count(*)
        from public.assessment_scores ass
        where ass.student_id = s.id
          and ass.status = 'missing'
      ) >= r.threshold)
      or (r.indicator = 'dna_dns_count' and (
        select count(*)
        from public.assessment_scores ass
        where ass.student_id = s.id
          and ass.status in ('dna', 'dns')
      ) >= r.threshold)
      or (r.indicator = 'incomplete_record_count' and (
        select count(*)
        from public.assessment_scores ass
        where ass.student_id = s.id
          and ass.status = 'missing'
      ) >= r.threshold)
    )
    and not exists (
      select 1
      from public.at_risk_flags f
      where f.student_id = s.id
        and f.rule_id = r.id
        and f.status = 'open'
    );

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;
