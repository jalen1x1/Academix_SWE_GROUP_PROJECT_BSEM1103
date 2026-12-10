create or replace function public.publish_approved_results(p_submission_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_submission public.result_submissions%rowtype;
  v_count integer := 0;
  v_registration_count integer := 0;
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

  select count(*) into v_registration_count
  from public.course_registrations cr
  where cr.course_id = v_submission.course_id
    and cr.session_id = v_submission.session_id
    and cr.semester_id = v_submission.semester_id
    and cr.status = 'registered';

  select count(*) into v_count
  from public.results r
  where r.submission_id = p_submission_id;

  if v_registration_count = 0 or v_count <> v_registration_count then
    raise exception 'A complete result snapshot is required before publication.';
  end;
  if exists (
    select 1
    from public.results r
    where r.submission_id = p_submission_id
      and (r.numerical_percentage is null
        or r.letter_grade is null
        or r.grade_point is null)
  ) then
    raise exception 'Results must have calculated grades before publication.';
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