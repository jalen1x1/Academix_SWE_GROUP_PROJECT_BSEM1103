import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/student_portal_entities.dart';

class StudentPortalRepository {
  StudentPortalRepository(this._client);

  final SupabaseClient _client;

  Future<String> _studentRecordId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Authentication is required.');
    }

    final row = await _client
        .from('students')
        .select('id')
        .eq('user_id', userId)
        .maybeSingle();

    final id = row?['id'] as String?;
    if (id == null || id.isEmpty) {
      throw const AuthException('Student record not found.');
    }
    return id;
  }

  Future<StudentProfileSummary> getProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Authentication is required.');
    }

    final row = await _client
        .from('students')
        .select('student_id, first_name, last_name, status')
        .eq('user_id', userId)
        .single();

    return StudentProfileSummary(
      studentId: row['student_id'] as String,
      fullName: '${row['first_name']} ${row['last_name']}',
      status: row['status'] as String,
    );
  }

  Future<List<PublishedCourseResult>> listInstitutionPublishedResults() async {
    final rows = await _client
        .from('results')
        .select('id, course_id, numerical_percentage, letter_grade, grade_point, published_at, courses(code, title, credit_units), academic_sessions(name), semesters(name)')
        .eq('is_published', true)
        .order('published_at', ascending: false);

    return rows.map((row) {
      final course = row['courses'] as Map<String, dynamic>?;
      final session = row['academic_sessions'] as Map<String, dynamic>?;
      final semester = row['semesters'] as Map<String, dynamic>?;

      return PublishedCourseResult(
        resultId: row['id'] as String,
        courseId: row['course_id'] as String,
        courseCode: course?['code'] as String? ?? 'N/A',
        courseTitle: course?['title'] as String? ?? 'Course',
        creditUnits: (course?['credit_units'] as num?)?.toDouble() ?? 0,
        sessionName: session?['name'] as String? ?? 'Academic session',
        semesterName: semester?['name'] as String? ?? 'Semester',
        percentage: (row['numerical_percentage'] as num?)?.toDouble(),
        letterGrade: row['letter_grade'] as String?,
        gradePoint: (row['grade_point'] as num?)?.toDouble(),
        publishedAt: DateTime.parse(row['published_at'] as String),
      );
    }).toList();
  }

  Future<List<PublishedCourseResult>> listPublishedResults() async {
    final studentId = await _studentRecordId();
    final rows = await _client
        .from('results')
        .select('id, course_id, numerical_percentage, letter_grade, grade_point, published_at, courses(code, title, credit_units), academic_sessions(name), semesters(name)')
        .eq('student_id', studentId)
        .eq('is_published', true)
        .order('published_at', ascending: false);

    return rows.map((row) {
      final course = row['courses'] as Map<String, dynamic>?;
      final session = row['academic_sessions'] as Map<String, dynamic>?;
      final semester = row['semesters'] as Map<String, dynamic>?;

      return PublishedCourseResult(
        resultId: row['id'] as String,
        courseId: row['course_id'] as String,
        courseCode: course?['code'] as String? ?? 'N/A',
        courseTitle: course?['title'] as String? ?? 'Course',
        creditUnits: (course?['credit_units'] as num?)?.toDouble() ?? 0,
        sessionName: session?['name'] as String? ?? 'Academic session',
        semesterName: semester?['name'] as String? ?? 'Semester',
        percentage: (row['numerical_percentage'] as num?)?.toDouble(),
        letterGrade: row['letter_grade'] as String?,
        gradePoint: (row['grade_point'] as num?)?.toDouble(),
        publishedAt: DateTime.parse(row['published_at'] as String),
      );
    }).toList();
  }
}
