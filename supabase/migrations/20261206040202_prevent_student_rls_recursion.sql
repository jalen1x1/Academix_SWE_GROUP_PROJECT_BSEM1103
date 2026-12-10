do $migration$
begin
	execute 'create schema if not exists edutrack_private';
	execute 'revoke all on schema edutrack_private from public, anon';
	execute 'grant usage on schema edutrack_private to authenticated';

	execute $function_definition$
		create or replace function edutrack_private.lecturer_can_read_student(
			target_student uuid,
			target_institution uuid
		)
		returns boolean
		language sql
		stable
		security definer
		set search_path = ''
		as $function_body$
			select (select auth.uid()) is not null
				and public.has_role('lecturer', target_institution)
				and exists (
					select 1
					from public.course_registrations cr
					join public.lecturer_assignments la
						on la.course_id = cr.course_id
						and la.session_id = cr.session_id
						and la.semester_id = cr.semester_id
					join public.lecturers l on l.id = la.lecturer_id
					where cr.student_id = target_student
						and cr.institution_id = target_institution
						and la.institution_id = target_institution
						and l.institution_id = target_institution
						and l.user_id = (select auth.uid())
						and cr.status = 'registered'
						and la.is_active
				);
		$function_body$
	$function_definition$;

	execute 'revoke all on function edutrack_private.lecturer_can_read_student(uuid, uuid) from public, anon';
	execute 'grant execute on function edutrack_private.lecturer_can_read_student(uuid, uuid) to authenticated';

	execute $policy$
		alter policy students_own_record on public.students
		to authenticated
		using (
			user_id = (select auth.uid())
			or public.has_role('system_administrator', institution_id)
			or public.has_role('examination_officer', institution_id)
			or edutrack_private.lecturer_can_read_student(id, institution_id)
		)
	$policy$;
end
$migration$;
