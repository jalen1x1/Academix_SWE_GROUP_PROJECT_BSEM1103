create table if not exists public.student_appeals (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  course_id uuid references public.courses(id),
  session_id uuid references public.academic_sessions(id),
  semester_id uuid references public.semesters(id),
  category text not null,
  description text not null,
  assigned_reviewer_id uuid references auth.users(id),
  lecturer_response text,
  examination_comments text,
  resolution text,
  status text not null default 'submitted',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (btrim(description) <> ''),
  check (category in ('incorrect_score', 'missing_assessment', 'incorrect_grade', 'incorrect_total', 'missing_course_result', 'other')),
  check (status in ('submitted', 'under_review', 'awaiting_lecturer', 'resolved', 'rejected'))
);

create table if not exists public.appeal_attachments (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  appeal_id uuid not null references public.student_appeals(id) on delete cascade,
  file_name text not null,
  storage_path text not null,
  content_type text,
  uploaded_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.transcripts (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  transcript_type text not null,
  verification_code text not null unique,
  signature text,
  status text not null default 'issued',
  pdf_storage_path text,
  issued_by uuid references auth.users(id),
  issued_at timestamptz not null default now(),
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  check (transcript_type in ('unofficial', 'official')),
  check (status in ('issued', 'revoked'))
);

create table if not exists public.transcript_verifications (
  id uuid primary key default gen_random_uuid(),
  transcript_id uuid references public.transcripts(id),
  verification_code text not null,
  outcome text not null,
  requested_at timestamptz not null default now(),
  check (outcome in ('valid', 'revoked', 'not_found'))
);

create index if not exists idx_appeals_student on public.student_appeals(student_id, status, created_at desc);
create index if not exists idx_transcripts_student on public.transcripts(student_id, issued_at desc);

alter table public.student_appeals enable row level security;
alter table public.appeal_attachments enable row level security;
alter table public.transcripts enable row level security;
alter table public.transcript_verifications enable row level security;

create policy appeal_student_own on public.student_appeals for select using (
  exists (
    select 1 from public.students s
    where s.id = student_appeals.student_id
      and s.user_id = auth.uid()
  )
);

create policy appeal_student_insert on public.student_appeals for insert with check (
  exists (
    select 1 from public.students s
    where s.id = student_appeals.student_id
      and s.user_id = auth.uid()
      and s.institution_id = student_appeals.institution_id
  )
);

create policy appeal_officer_manage on public.student_appeals for all using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy appeal_attachment_student on public.appeal_attachments for select using (
  exists (
    select 1
    from public.student_appeals a
    join public.students s on s.id = a.student_id
    where a.id = appeal_attachments.appeal_id
      and s.user_id = auth.uid()
  )
);

create policy transcript_student_own on public.transcripts for select using (
  exists (
    select 1 from public.students s
    where s.id = transcripts.student_id
      and s.user_id = auth.uid()
  )
  or public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy transcript_officer_issue on public.transcripts for insert with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create policy transcript_officer_update on public.transcripts for update using (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
) with check (
  public.has_role('system_administrator', institution_id)
  or public.has_role('examination_officer', institution_id)
);

create or replace function public.create_student_appeal(
  p_course_id uuid,
  p_session_id uuid,
  p_semester_id uuid,
  p_category text,
  p_description text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_student public.students%rowtype;
  v_appeal_id uuid;
begin
  select * into v_student
  from public.students
  where user_id = auth.uid()
  for share;

  if not found then
    raise exception 'Student account not found.';
  end;
  if p_description is null or btrim(p_description) = '' then
    raise exception 'Appeal description is required.';
  end;

  v_appeal_id := gen_random_uuid();
  insert into public.student_appeals (
    id, institution_id, student_id, course_id,
    session_id, semester_id, category, description
  ) values (
    v_appeal_id, v_student.institution_id, v_student.id, p_course_id,
    p_session_id, p_semester_id, p_category, btrim(p_description)
  );

  perform public.record_audit_event(
    v_student.institution_id,
    'student_appeal_submitted',
    'student_appeal',
    v_appeal_id::text,
    null,
    jsonb_build_object('category', p_category),
    p_description
  );
  return v_appeal_id;
end;
$$;
