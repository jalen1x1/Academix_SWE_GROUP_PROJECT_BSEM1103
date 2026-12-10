import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/dashboard_data.dart';
import '../domain/dashboard_role.dart';

class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DashboardIdentity> loadIdentity() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No signed-in user.');

    final profile = await _client
        .from('users')
        .select('display_name,email,institution_id,institutions(name)')
        .eq('id', user.id)
        .single();
    final institutionId = profile['institution_id'] as String?;
    if (institutionId == null) throw StateError('No institution assigned.');

    final assignments = await _client
        .from('user_roles')
        .select('roles(name)')
        .eq('user_id', user.id)
        .eq('institution_id', institutionId)
        .eq('is_active', true);
    final assigned = assignments
        .map((row) {
          final relation = row['roles'] as Map<String, dynamic>?;
          return DashboardRole.fromDatabase(relation?['name'] as String? ?? '');
        })
        .whereType<DashboardRole>()
        .toSet();
    final roles = DashboardRole.values.where(assigned.contains).toList();
    if (roles.isEmpty) throw StateError('No active role assigned.');

    final institution = profile['institutions'] as Map<String, dynamic>?;
    return DashboardIdentity(
      userId: user.id,
      displayName:
          (profile['display_name'] as String?)?.trim().isNotEmpty == true
          ? (profile['display_name'] as String).trim()
          : (user.email ?? 'Account'),
      email: user.email ?? '',
      institutionId: institutionId,
      institutionName: institution?['name'] as String? ?? 'Institution',
      roles: roles,
    );
  }

  @override
  Future<List<DashboardCourse>> loadCourses(
    DashboardIdentity identity,
    DashboardRole role,
  ) async {
    if (role == DashboardRole.lecturer) {
      final lecturer = await _client
          .from('lecturers')
          .select('id')
          .eq('user_id', identity.userId)
          .eq('institution_id', identity.institutionId)
          .single();
      final rows = await _client
          .from('lecturer_assignments')
          .select(
            'course_id,session_id,semester_id,courses(code,title,credit_units),academic_sessions(name),semesters(name)',
          )
          .eq('institution_id', identity.institutionId)
          .eq('lecturer_id', lecturer['id'])
          .eq('is_active', true);
      return rows.map((row) => _courseFromRelation(row)).toList();
    }
    if (role == DashboardRole.student) {
      final student = await _client
          .from('students')
          .select('id')
          .eq('user_id', identity.userId)
          .eq('institution_id', identity.institutionId)
          .single();
      final rows = await _client
          .from('course_registrations')
          .select(
            'course_id,session_id,semester_id,courses(code,title,credit_units),academic_sessions(name),semesters(name)',
          )
          .eq('institution_id', identity.institutionId)
          .eq('student_id', student['id'])
          .eq('status', 'registered');
      return rows.map((row) => _courseFromRelation(row)).toList();
    }
    final rows = await _client
        .from('courses')
        .select('code,title,credit_units')
        .eq('institution_id', identity.institutionId)
        .order('code');
    return rows
        .map(
          (row) => DashboardCourse(
            code: row['code'] as String,
            title: row['title'] as String,
            credits: row['credit_units'] as num,
          ),
        )
        .toList();
  }

  DashboardCourse _courseFromRelation(Map<String, dynamic> row) {
    final course = row['courses'] as Map<String, dynamic>;
    final session = row['academic_sessions'] as Map<String, dynamic>?;
    final semester = row['semesters'] as Map<String, dynamic>?;
    return DashboardCourse(
      code: course['code'] as String,
      title: course['title'] as String,
      credits: course['credit_units'] as num,
      session: session?['name'] as String?,
      semester: semester?['name'] as String?,
      courseId: row['course_id'] as String?,
      sessionId: row['session_id'] as String?,
      semesterId: row['semester_id'] as String?,
    );
  }

  @override
  Future<List<DashboardStudent>> loadStudents(
    DashboardIdentity identity,
  ) async {
    final rows = await _client
        .from('students')
        .select('student_id,first_name,last_name,status')
        .eq('institution_id', identity.institutionId)
        .order('last_name');
    return rows
        .map(
          (row) => DashboardStudent(
            studentId: row['student_id'] as String,
            name: '${row['first_name']} ${row['last_name']}',
            status: row['status'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
