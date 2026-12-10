create extension if not exists pgcrypto;

create table if not exists public.results (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  registration_id uuid not null references public.course_registrations(id) on delete cascade,
  submission_id uuid not null references public.result_submissions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  session_id uuid not null references public.academic_sessions(id) on delete cascade,
  semester_id uuid not null references public.semesters(id) on delete cascade,
  policy_version_id uuid references public.grading_policy_versions(id),
  numerical_percentage numeric(7,2),
  letter_grade text,
  grade_point numeric(5,2),
  status text not null default 'draft',
  is_published boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(registration_id, submission_id),
  check (status in ('draft', 'approved', 'published', 'archived')),
  check (letter_grade is null or letter_grade in ('A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'F'))
);

create table if not exists public.result_reviews (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  submission_id uuid not null references public.result_submissions(id) on delete cascade,
  reviewer_id uuid not null references auth.users(id),
  from_status text not null,
  to_status text not null,
  reason text,
  created_at timestamptz not null default now(),
  check (reason is null or btrim(reason) <> '')
);

create table if not exists public.result_publications (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  submission_id uuid not null references public.result_submissions(id) on delete cascade,
  published_by uuid not null references auth.users(id),
  scheduled_at timestamptz,
  published_at timestamptz,
  status text not null default 'scheduled',
  reason text,
  created_at timestamptz not null default now(),
  check (status in ('scheduled', 'published', 'cancelled'))
);

create table if not exists public.result_corrections (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  result_id uuid not null references public.results(id) on delete cascade,
  requested_by uuid not null references auth.users(id),
  approved_by uuid references auth.users(id),
  original_percentage numeric(7,2),
  new_percentage numeric(7,2),
  original_letter_grade text,
  new_letter_grade text,
  original_grade_point numeric(5,2),
  new_grade_point numeric(5,2),
  reason text not null,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  check (btrim(reason) <> ''),
  check (status in ('pending', 'approved', 'rejected'))
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid references public.institutions(id) on delete cascade,
  actor_id uuid references auth.users(id),
  actor_role text,
  action text not null,
  entity_type text not null,
  entity_id text,
  previous_value jsonb,
  new_value jsonb,
  reason text,
  session_id text,
  created_at timestamptz not null default now(),
  previous_hash text,
  entry_hash text not null
);

create index if not exists idx_result_submissions_status on public.result_submissions(status);
create index if not exists idx_result_submissions_institution on public.result_submissions(institution_id, status);
create index if not exists idx_results_registration on public.results(registration_id);
create index if not exists idx_result_reviews_submission on public.result_reviews(submission_id, created_at desc);
create index if not exists idx_audit_logs_entity on public.audit_logs(entity_type, entity_id, created_at desc);

create or replace function public.record_audit_event(
  p_institution_id uuid,
  p_action text,
  p_entity_type text,
  p_entity_id text,
  p_previous_value jsonb default null,
  p_new_value jsonb default null,
  p_reason text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_previous_hash text;
  v_canonical text;
  v_hash text;
  v_id uuid;
begin
  select entry_hash into v_previous_hash
  from public.audit_logs
  where institution_id = p_institution_id
  order by created_at desc, id desc
  limit 1;

  v_id := gen_random_uuid();
  v_canonical := jsonb_build_object(
    'id', v_id,
    'institution_id', p_institution_id,
    'actor_id', auth.uid(),
    'action', p_action,
    'entity_type', p_entity_type,
    'entity_id', p_entity_id,
    'previous_value', p_previous_value,
    'new_value', p_new_value,
    'reason', p_reason,
    'previous_hash', v_previous_hash
  )::text;
  v_hash := encode(digest(v_canonical, 'sha256'), 'hex');

  insert into public.audit_logs (
    id, institution_id, actor_id, action, entity_type, entity_id,
    previous_value, new_value, reason, previous_hash, entry_hash
  ) values (
    v_id, p_institution_id, auth.uid(), p_action, p_entity_type, p_entity_id,
    p_previous_value, p_new_value, p_reason, v_previous_hash, v_hash
  );
  return v_id;
end;
$$;

create or replace function public.transition_result_submission(
  p_submission_id uuid,
  p_to_status text,
  p_reason text default null
)
returns public.result_submissions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_submission public.result_submissions%rowtype;
  v_previous_status text;
  v_is_lecturer boolean;
  v_is_officer boolean;
begin
  select * into v_submission
  from public.result_submissions
  where id = p_submission_id
  for update;

  if not found then
    raise exception 'Result submission not found.';
  end;

  v_previous_status := v_submission.status;
  v_is_lecturer := exists (
    select 1 from public.lecturers l
    where l.id = v_submission.lecturer_id and l.user_id = auth.uid()
  );
  v_is_officer := public.has_role('examination_officer', v_submission.institution_id);

  if p_to_status = 'submitted' then
    if not v_is_lecturer or v_submission.status <> 'draft' then
      raise exception 'Only the assigned lecturer may submit a draft.';
    end;
  elsif p_to_status = 'under_review' then
    if not v_is_officer or v_submission.status <> 'submitted' then
      raise exception 'Only an examination officer may begin review.';
    end;
  elsif p_to_status = 'rejected' then
    if not v_is_officer or v_submission.status not in ('submitted', 'under_review') then
      raise exception 'Only an examination officer may reject a submitted result.';
    end;
    if p_reason is null or btrim(p_reason) = '' then
      raise exception 'A rejection reason is required.';
    end;
  elsif p_to_status = 'approved' then
    if not v_is_officer or v_submission.status <> 'under_review' then
      raise exception 'Only an examination officer may approve a reviewed result.';
    end;
  elsif p_to_status = 'published' then
    if not v_is_officer or v_submission.status <> 'approved' then
      raise exception 'Only an examination officer may publish approved results.';
    end;
  elsif p_to_status = 'draft' then
    if not v_is_lecturer or v_submission.status <> 'rejected' then
      raise exception 'Only the assigned lecturer may reopen a rejected result.';
    end;
  else
    raise exception 'Unsupported result submission status: %', p_to_status;
  end;

  insert into public.result_reviews (
    institution_id, submission_id, reviewer_id,
    from_status, to_status, reason
  ) values (
    v_submission.institution_id, v_submission.id, auth.uid(),
    v_submission.status, p_to_status, p_reason
  );

  update public.result_submissions
  set status = p_to_status,
      submitted_at = case when p_to_status = 'submitted' then now() else submitted_at end,
      submitted_by = case when p_to_status = 'submitted' then auth.uid() else submitted_by end,
      updated_at = now()
  where id = p_submission_id
  returning * into v_submission;

  perform public.record_audit_event(
    v_submission.institution_id,
    'result_transition_' || p_to_status,
    'result_submission',
    p_submission_id::text,
    jsonb_build_object('status', v_previous_status),
    jsonb_build_object('status', p_to_status),
    p_reason
  );

  return v_submission;
end;
$$;

create or replace function public.create_approved_result_snapshot(p_submission_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_submission public.result_submissions%rowtype;
  v_count integer := 0;
begin
  select * into v_submission
  from public.result_submissions
  where id = p_submission_id
  for update;

  if not found then
    raise exception 'Result submission not found.';
  end;
  if v_submission.status <> 'approved' then
    raise exception 'Results can only be snapshotted after approval.';
  end;
  if not public.has_role('examination_officer', v_submission.institution_id)
     and not public.has_role('system_administrator', v_submission.institution_id) then
    raise exception 'Result approval permission required.';
  end;

  insert into public.results (
    institution_id, registration_id, submission_id, student_id,
    course_id, session_id, semester_id, policy_version_id,
    numerical_percentage, status
  )
  select
    cr.institution_id,
    cr.id,
    v_submission.id,
    cr.student_id,
    cr.course_id,
    cr.session_id,
    cr.semester_id,
    v_submission.grading_policy_version_id,
    null,
    'approved'
  from public.course_registrations cr
  where cr.course_id = v_submission.course_id
    and cr.session_id = v_submission.session_id
    and cr.semester_id = v_submission.semester_id
    and cr.status = 'registered'
  on conflict (registration_id, submission_id) do nothing;

  get diagnostics v_count = row_count;
  perform public.record_audit_event(
    v_submission.institution_id,
    'result_snapshot_created',
    'result_submission',
    p_submission_id::text,
    null,
    jsonb_build_object('result_count', v_count)
  );
  return v_count;
end;
$$;

create or replace function public.publish_approved_results(p_submission_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_submission public.result_submissions%rowtype;
  v_count integer := 0;
begin
  select * into v_submission
  from public.result_submissions
  where id = p_submission_id
  for update;

  if not found then
    raise exception 'Result submission not found.';
  end;
  if v_submission.status <> 'approved' then
    raise exception 'Only approved results can be published.';
  end;
  if not public.has_role('examination_officer', v_submission.institution_id) then
    raise exception 'Examination Officer permission required.';
  end;

  with published as (
    update public.results r
    set is_published = true,
        status = 'published',
        published_at = now(),
        updated_at = now()
    where r.submission_id = p_submission_id
      and r.status = 'approved'
    returning r.id
  )
  select count(*) into v_count from published;

  insert into public.result_publications (
    institution_id, submission_id, published_by, published_at, status
  ) values (
    v_submission.institution_id, p_submission_id, auth.uid(), now(), 'published'
  );

  perform public.transition_result_submission(p_submission_id, 'published');
  perform public.record_audit_event(
    v_submission.institution_id,
    'results_published',
    'result_submission',
    p_submission_id::text,
    null,
    jsonb_build_object('published_count', v_count)
  );

  return v_count;
end;
$$;

create or replace function public.request_result_correction(
  p_result_id uuid,
  p_new_percentage numeric,
  p_new_letter_grade text,
  p_new_grade_point numeric,
  p_reason text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result public.results%rowtype;
  v_id uuid;
begin
  if p_reason is null or btrim(p_reason) = '' then
    raise exception 'A correction reason is required.';
  end;

  select * into v_result
  from public.results
  where id = p_result_id
  for update;

  if not found then
    raise exception 'Result not found.';
  end;
  if not public.has_role('examination_officer', v_result.institution_id)
     and not public.has_role('system_administrator', v_result.institution_id) then
    raise exception 'Correction permission required.';
  end;
  if not v_result.is_published then
    raise exception 'Only published results can be corrected through this workflow.';
  end;

  v_id := gen_random_uuid();
  insert into public.result_corrections (
    id, institution_id, result_id, requested_by,
    original_percentage, new_percentage,
    original_letter_grade, new_letter_grade,
    original_grade_point, new_grade_point, reason
  ) values (
    v_id, v_result.institution_id, p_result_id, auth.uid(),
    v_result.numerical_percentage, p_new_percentage,
    v_result.letter_grade, p_new_letter_grade,
    v_result.grade_point, p_new_grade_point, btrim(p_reason)
  );

  perform public.record_audit_event(
    v_result.institution_id,
    'result_correction_requested',
    'result',
    p_result_id::text,
    null,
    jsonb_build_object('new_percentage', p_new_percentage, 'new_letter_grade', p_new_letter_grade),
    p_reason
  );
  return v_id;
end;
$$;

alter table public.results enable row level security;
alter table public.result_reviews enable row level security;
alter table public.result_publications enable row level security;
alter table public.result_corrections enable row level security;
alter table public.audit_logs enable row level security;

create policy result_student_read on public.results for select using (
  institution_id = public.current_institution_id()
  and (
    public.has_role('system_administrator', institution_id)
    or public.has_role('examination_officer', institution_id)
    or (is_published and exists (
      select 1 from public.students s
      where s.id = results.student_id and s.user_id = auth.uid()
    ))
  )
);

create policy review_officer_read on public.result_reviews for select using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy publication_officer_read on public.result_publications for select using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy correction_officer_read on public.result_corrections for select using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy audit_admin_read on public.audit_logs for select using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

revoke insert, update, delete on public.result_submissions from authenticated;
revoke insert, update, delete on public.results from authenticated;
revoke insert, update, delete on public.result_reviews from authenticated;
revoke insert, update, delete on public.result_publications from authenticated;
revoke insert, update, delete on public.result_corrections from authenticated;
revoke insert, update, delete on public.audit_logs from authenticated;
