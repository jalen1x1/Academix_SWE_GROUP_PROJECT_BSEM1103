create or replace function public.create_approved_result_snapshot(p_submission_id uuid)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_submission public.result_submissions%rowtype;
  v_registration public.course_registrations%rowtype;
  v_percentage numeric(7,2);
  v_boundary public.grade_boundaries%rowtype;
  v_boundary_count integer;
  v_total_weight numeric(9,2);
  v_assessment_count integer;
  v_invalid_score_count integer;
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
  if v_submission.grading_policy_version_id is null then
    raise exception 'A grading policy version is required before snapshot creation.';
  end;

  select coalesce(sum(weight_percentage), 0), count(*)
  into v_total_weight, v_assessment_count
  from public.assessments
  where course_id = v_submission.course_id
    and session_id = v_submission.session_id
    and semester_id = v_submission.semester_id
    and institution_id = v_submission.institution_id
    and status <> 'archived';

  if v_assessment_count = 0 or abs(v_total_weight - 100) > 0.001 then
    raise exception 'Assessment weights must equal 100 percent before snapshot creation.';
  end;

  if not exists (
    select 1
    from public.grading_policy_versions gpv
    where gpv.id = v_submission.grading_policy_version_id
      and gpv.institution_id = v_submission.institution_id
  ) then
    raise exception 'The selected grading policy version is not valid for this institution.';
  end;

  for v_registration in
    select cr.*
    from public.course_registrations cr
    where cr.course_id = v_submission.course_id
      and cr.session_id = v_submission.session_id
      and cr.semester_id = v_submission.semester_id
      and cr.institution_id = v_submission.institution_id
      and cr.status = 'registered'
  loop
    select count(*)
    into v_invalid_score_count
    from public.assessments a
    left join public.assessment_scores ass
      on ass.assessment_id = a.id
     and ass.registration_id = v_registration.id
    where a.course_id = v_submission.course_id
      and a.session_id = v_submission.session_id
      and a.semester_id = v_submission.semester_id
      and a.institution_id = v_submission.institution_id
      and a.status <> 'archived'
      and (ass.id is null
        or ass.status <> 'numerical'
        or ass.score is null
        or ass.score < 0
        or ass.score > a.maximum_score);

    if v_invalid_score_count > 0 then
      raise exception 'All registered students must have valid numerical assessment scores.';
    end;

    select round(coalesce(sum((ass.score / a.maximum_score) * a.weight_percentage), 0), 2)
    into v_percentage
    from public.assessments a
    join public.assessment_scores ass
      on ass.assessment_id = a.id
     and ass.registration_id = v_registration.id
    where a.course_id = v_submission.course_id
      and a.session_id = v_submission.session_id
      and a.semester_id = v_submission.semester_id
      and a.institution_id = v_submission.institution_id
      and a.status <> 'archived';

    select count(*)
    into v_boundary_count
    from public.grade_boundaries gb
    where gb.policy_version_id = v_submission.grading_policy_version_id
      and gb.institution_id = v_submission.institution_id
      and v_percentage >= gb.minimum_percentage
      and v_percentage <= gb.maximum_percentage;

    if v_boundary_count <> 1 then
      raise exception 'Exactly one grade boundary must cover calculated percentage %.', v_percentage;
    end;

    select * into v_boundary
    from public.grade_boundaries gb
    where gb.policy_version_id = v_submission.grading_policy_version_id
      and gb.institution_id = v_submission.institution_id
      and v_percentage >= gb.minimum_percentage
      and v_percentage <= gb.maximum_percentage;

    insert into public.results (
      institution_id, registration_id, submission_id, student_id,
      course_id, session_id, semester_id, policy_version_id,
      numerical_percentage, letter_grade, grade_point, status
    ) values (
      v_submission.institution_id, v_registration.id, v_submission.id,
      v_registration.student_id, v_submission.course_id,
      v_submission.session_id, v_submission.semester_id,
      v_submission.grading_policy_version_id,
      v_percentage, v_boundary.letter_grade, v_boundary.grade_point,
      'approved'
    )
    on conflict (registration_id, submission_id) do update
    set policy_version_id = excluded.policy_version_id,
        numerical_percentage = excluded.numerical_percentage,
        letter_grade = excluded.letter_grade,
        grade_point = excluded.grade_point,
        status = 'approved',
        is_published = false,
        published_at = null,
        updated_at = now();

    v_count := v_count + 1;
  end loop;

  if v_count = 0 then
    raise exception 'No registered course registrations exist for this snapshot.';
  end;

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
