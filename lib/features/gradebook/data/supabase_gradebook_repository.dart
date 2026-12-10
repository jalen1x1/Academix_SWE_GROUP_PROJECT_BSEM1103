import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/gradebook_entities.dart';
import '../domain/gradebook_repository.dart';

class SupabaseGradebookRepository implements GradebookRepository {
  SupabaseGradebookRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<GradebookAssessment>> listAssessments({
    required String courseId,
    required String sessionId,
    required String semesterId,
  }) async {
    final rows = await _client
        .from('assessments')
        .select('id, name, assessment_type, maximum_score, weight_percentage')
        .eq('course_id', courseId)
        .eq('session_id', sessionId)
        .eq('semester_id', semesterId)
        .neq('status', 'archived')
        .order('created_at');

    return rows
        .map((row) => GradebookAssessment(
              id: row['id'] as String,
              name: row['name'] as String,
              type: row['assessment_type'] as String,
              maximumScore: (row['maximum_score'] as num).toDouble(),
              weightPercentage: (row['weight_percentage'] as num).toDouble(),
            ))
        .toList();
  }

  @override
  Future<List<GradebookStudent>> listStudents({
    required String courseId,
    required String sessionId,
    required String semesterId,
  }) async {
    final rows = await _client
        .from('course_registrations')
        .select('id, students(id, student_id, first_name, last_name)')
        .eq('course_id', courseId)
        .eq('session_id', sessionId)
        .eq('semester_id', semesterId)
        .eq('status', 'registered');

    return rows.map((row) {
      final student = row['students'] as Map<String, dynamic>;
      final fullName = '${student['first_name']} ${student['last_name']}';
      return GradebookStudent(
        registrationId: row['id'] as String,
        recordId: student['id'] as String,
        studentId: student['student_id'] as String,
        fullName: fullName,
      );
    }).toList();
  }

  @override
  Future<List<GradebookScore>> listScores({
    required String courseId,
    required String sessionId,
    required String semesterId,
  }) async {
    final assessmentRows = await listAssessments(
      courseId: courseId,
      sessionId: sessionId,
      semesterId: semesterId,
    );
    final assessmentIds = assessmentRows.map((item) => item.id).toList();
    if (assessmentIds.isEmpty) return [];

    final rows = await _client
        .from('assessment_scores')
        .select('assessment_id, registration_id, status, score')
        .inFilter('assessment_id', assessmentIds);

    return rows
        .map((row) => GradebookScore(
              assessmentId: row['assessment_id'] as String,
              registrationId: row['registration_id'] as String,
              status: row['status'] as String,
              score: row['score'] == null
                  ? null
                  : (row['score'] as num).toDouble(),
            ))
        .toList();
  }

  @override
  Future<void> deleteScore({required String assessmentId, required String registrationId}) async {
    await _client
        .from('assessment_scores')
        .delete()
        .eq('assessment_id', assessmentId)
        .eq('registration_id', registrationId);
  }

  @override
  Future<void> saveScore({
    required String assessmentId,
    required String registrationId,
    required String studentId,
    required String status,
    double? score,
  }) async {
    if (!{'missing', 'numerical', 'dna', 'dns'}.contains(status)) {
      throw ArgumentError('Invalid score status.');
    }

    if (status == 'numerical' && score == null) {
      throw ArgumentError('Numerical status requires a score.');
    }
    if (status != 'numerical' && score != null) {
      throw ArgumentError('Special statuses must not contain a numerical score.');
    }

    final assessment = await _client
        .from('assessments')
        .select('institution_id')
        .eq('id', assessmentId)
        .single();

    await _client.from('assessment_scores').upsert(
      {
        'institution_id': assessment['institution_id'],
        'assessment_id': assessmentId,
        'registration_id': registrationId,
        'student_id': studentId,
        'status': status,
        'score': status == 'numerical' ? score : null,
        'entered_by': _client.auth.currentUser?.id,
        'entered_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'assessment_id,registration_id',
    );
  }
}
