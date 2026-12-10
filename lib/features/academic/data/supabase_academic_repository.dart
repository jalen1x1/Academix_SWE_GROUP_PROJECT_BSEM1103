import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/academic_entities.dart';
import '../domain/academic_repository.dart';

class SupabaseAcademicRepository implements AcademicRepository {
  SupabaseAcademicRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> getCurrentInstitutionId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Authentication is required.');
    }

    final row = await _client
        .from('users')
        .select('institution_id')
        .eq('id', userId)
        .maybeSingle();

    final institutionId = row?['institution_id'] as String?;
    if (institutionId == null || institutionId.isEmpty) {
      throw const AuthException('No institution is assigned to this account.');
    }
    return institutionId;
  }

  @override
  Future<List<FacultySummary>> listFaculties() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('faculties')
        .select('id, code, name')
        .eq('institution_id', institutionId)
        .eq('is_active', true)
        .order('name');

    return rows.map((row) => FacultySummary(
      id: row['id'] as String,
      code: row['code'] as String,
      name: row['name'] as String,
    )).toList();
  }

  @override
  Future<FacultySummary> createFaculty({required String code, required String name}) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client.from('faculties').insert({
      'institution_id': institutionId,
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
    }).select('id, code, name').single();

    return FacultySummary(
      id: row['id'] as String,
      code: row['code'] as String,
      name: row['name'] as String,
    );
  }

  @override
  Future<List<DepartmentSummary>> listDepartments() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('departments')
        .select('id, code, name')
        .eq('institution_id', institutionId)
        .eq('is_active', true)
        .order('name');

    return rows
        .map((row) => DepartmentSummary(
              id: row['id'] as String,
              code: row['code'] as String,
              name: row['name'] as String,
            ))
        .toList();
  }

  @override
  Future<List<ProgrammeSummary>> listProgrammes() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('programmes')
        .select('id, code, name')
        .eq('institution_id', institutionId)
        .eq('is_active', true)
        .order('name');

    return rows
        .map(
          (row) => ProgrammeSummary(
            id: row['id'] as String,
            code: row['code'] as String,
            name: row['name'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<DepartmentSummary> createDepartment({required String facultyId, required String code, required String name}) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client.from('departments').insert({
      'institution_id': institutionId,
      'faculty_id': facultyId,
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
    }).select('id, code, name').single();

    return DepartmentSummary(
      id: row['id'] as String,
      code: row['code'] as String,
      name: row['name'] as String,
    );
  }

  @override
  Future<void> registerStudent({required String studentId, required String firstName, required String lastName, required String departmentId, required String programmeId, required int admissionYear, required String email, required String temporaryPassword}) async {
    final institutionId = await getCurrentInstitutionId();
    await _client.functions.invoke('provision-academic-user', body: {
      'role': 'student',
      'email': email.trim().toLowerCase(),
      'password': temporaryPassword,
      'displayName': '$firstName $lastName',
      'studentId': studentId.trim().toUpperCase(),
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'departmentId': departmentId,
      'programmeId': programmeId,
      'admissionYear': admissionYear,
      'institutionId': institutionId,
    });
  }

  @override
  Future<void> registerLecturer({required String staffId, required String firstName, required String lastName, required String departmentId, required String email, required String temporaryPassword}) async {
    final institutionId = await getCurrentInstitutionId();
    await _client.functions.invoke('provision-academic-user', body: {
      'role': 'lecturer',
      'email': email.trim().toLowerCase(),
      'password': temporaryPassword,
      'displayName': '$firstName $lastName',
      'staffId': staffId.trim().toUpperCase(),
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'departmentId': departmentId,
      'institutionId': institutionId,
    });
  }

  @override
  Future<ProgrammeSummary> createProgramme({
    required String departmentId,
    required String code,
    required String name,
  }) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client
        .from('programmes')
        .insert({
          'institution_id': institutionId,
          'department_id': departmentId,
          'code': code.trim().toUpperCase(),
          'name': name.trim(),
        })
        .select('id, code, name')
        .single();

    return ProgrammeSummary(
      id: row['id'] as String,
      code: row['code'] as String,
      name: row['name'] as String,
    );
  }

  @override
  Future<List<AcademicReference>> listSessions() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client.from('academic_sessions').select('id,name').eq('institution_id', institutionId).order('name');
    return rows.map((row) => AcademicReference(id: row['id'] as String, code: row['name'] as String, name: row['name'] as String)).toList();
  }

  @override
  Future<List<AcademicReference>> listSemesters() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client.from('semesters').select('id,name').eq('institution_id', institutionId).order('sort_order');
    return rows.map((row) => AcademicReference(id: row['id'] as String, code: row['name'] as String, name: row['name'] as String)).toList();
  }

  @override
  Future<void> registerStudentCourse({required String studentId, required String courseId, required String sessionId, required String semesterId}) async {
    final institutionId = await getCurrentInstitutionId();
    await _client.from('course_registrations').insert({
      'institution_id': institutionId,
      'student_id': studentId,
      'course_id': courseId,
      'session_id': sessionId,
      'semester_id': semesterId,
      'status': 'registered',
    });
  }

  @override
  Future<List<StudentSummary>> listStudents() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client.from('students').select('id, student_id, first_name, last_name').eq('institution_id', institutionId).order('last_name');
    return rows.map((row) => StudentSummary(id: row['id'] as String, studentId: row['student_id'] as String, name: '${row['first_name']} ${row['last_name']}')).toList();
  }

  @override
  Future<List<LecturerSummary>> listLecturers() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client.from('lecturers').select('id, staff_id, first_name, last_name, department_id').eq('institution_id', institutionId).order('last_name');
    return rows.map((row) => LecturerSummary(id: row['id'] as String, staffId: row['staff_id'] as String, name: '${row['first_name']} ${row['last_name']}', departmentId: row['department_id'] as String)).toList();
  }

  @override
  Future<void> assignLecturerCourse({required String lecturerId, required String courseId, required String sessionId, required String semesterId}) async {
    final institutionId = await getCurrentInstitutionId();
    await _client.from('lecturer_assignments').insert({
      'institution_id': institutionId,
      'lecturer_id': lecturerId,
      'course_id': courseId,
      'session_id': sessionId,
      'semester_id': semesterId,
      'is_active': true,
    });
  }

  @override
  Future<List<CourseSummary>> listCourses() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('courses')
        .select('id, code, title, credit_units, status')
        .eq('institution_id', institutionId)
        .order('code');

    return rows
        .map(
          (row) => CourseSummary(
            id: row['id'] as String,
            code: row['code'] as String,
            title: row['title'] as String,
            creditUnits: (row['credit_units'] as num).toDouble(),
            status: row['status'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<CourseSummary> createCourse({
    required String departmentId,
    required String? programmeId,
    required String code,
    required String title,
    required double creditUnits,
  }) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client
        .from('courses')
        .insert({
          'institution_id': institutionId,
          'department_id': departmentId,
          'programme_id': programmeId,
          'code': code.trim().toUpperCase(),
          'title': title.trim(),
          'credit_units': creditUnits,
        })
        .select('id, code, title, credit_units, status')
        .single();

    return CourseSummary(
      id: row['id'] as String,
      code: row['code'] as String,
      title: row['title'] as String,
      creditUnits: (row['credit_units'] as num).toDouble(),
      status: row['status'] as String,
    );
  }
}
