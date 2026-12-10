create or replace function public.prevent_assessment_score_changes_after_submission()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_assessment_id uuid;
  v_registration_id uuid;
  v_student_id uuid;
  v_institution_id uuid;
  v_course_id uuid;
  v_session_id uuid;
  v_semester_id uuid;
  v_submission_status text;
begin
  if tg_op = 'UPDATE' then
    if new.assessment_id is distinct from old.assessment_id
       or new.registration_id is distinct from old.registration_id
       or new.student_id is distinct from old.student_id
       or new.institution_id is distinct from old.institution_id then
      raise exception 'A score cannot be moved to another student or assessment.';
    end if;
  end if;

  if tg_op = 'DELETE' then
    v_assessment_id := old.assessment_id;
    v_registration_id := old.registration_id;
    v_student_id := old.student_id;
  else
    v_assessment_id := new.assessment_id;
    v_registration_id := new.registration_id;
    v_student_id := new.student_id;
  end if;

  select a.institution_id, a.course_id, a.session_id, a.semester_id
  into v_institution_id, v_course_id, v_session_id, v_semester_id
  from public.assessments a
  join public.course_registrations cr
    on cr.id = v_registration_id
   and cr.institution_id = a.institution_id
   and cr.student_id = v_student_id
   and cr.course_id = a.course_id
   and cr.session_id = a.session_id
   and cr.semester_id = a.semester_id
  where a.id = v_assessment_id;

  if not found then
    raise exception 'Score must match its assessment and course registration.';
  end if;

  select rs.status into v_submission_status
  from public.result_submissions rs
  where rs.institution_id = v_institution_id
    and rs.course_id = v_course_id
    and rs.session_id = v_session_id
    and rs.semester_id = v_semester_id
  for update;

  if found and v_submission_status <> 'draft' then
    raise exception 'Scores are locked while the result submission is not a draft.';
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create trigger trg_lock_assessment_scores_after_submission
  before insert or update or delete on public.assessment_scores
  for each row execute function public.prevent_assessment_score_changes_after_submission();