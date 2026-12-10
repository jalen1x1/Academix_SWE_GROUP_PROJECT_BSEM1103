alter policy students_own_record on public.students
to authenticated
using (
	user_id = (select auth.uid())
	or public.has_role('system_administrator', institution_id)
	or public.has_role('examination_officer', institution_id)
	or (
		public.has_role('lecturer', institution_id)
		and exists (
			select 1
			from public.course_registrations cr
			join public.lecturer_assignments la
				on la.course_id = cr.course_id
				and la.session_id = cr.session_id
				and la.semester_id = cr.semester_id
			join public.lecturers l on l.id = la.lecturer_id
			where cr.student_id = students.id
				and cr.institution_id = students.institution_id
				and la.institution_id = students.institution_id
				and l.institution_id = students.institution_id
				and l.user_id = (select auth.uid())
				and la.is_active
		)
	)
);

alter policy lecturer_profile_own on public.lecturers
to authenticated
using (
	user_id = (select auth.uid())
	or public.has_role('system_administrator', institution_id)
	or public.has_role('examination_officer', institution_id)
);

alter policy officer_profile_own on public.examination_officers
to authenticated
using (
	user_id = (select auth.uid())
	or public.has_role('system_administrator', institution_id)
);

alter policy user_roles_own on public.user_roles
to authenticated
using (
	user_id = (select auth.uid())
	or public.has_role('system_administrator', institution_id)
);

alter policy users_own_profile on public.users
to authenticated
using (id = (select auth.uid()));
