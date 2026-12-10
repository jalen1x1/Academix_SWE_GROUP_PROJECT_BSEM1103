import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/analytics_entities.dart';

class AnalyticsRepository {
  AnalyticsRepository(this._client);

  final SupabaseClient _client;

  Future<InstitutionalMetrics> getMetrics() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Authentication is required.');
    }

    final profile = await _client
        .from('users')
        .select('institution_id')
        .eq('id', userId)
        .maybeSingle();

    final institutionId = profile?['institution_id'] as String?;
    if (institutionId == null) {
      throw const AuthException('No institution is assigned to this account.');
    }

    final row = await _client
        .from('administrator_academic_metrics')
        .select()
        .eq('institution_id', institutionId)
        .maybeSingle();

    if (row == null) {
      throw const PostgrestException(message: 'Institutional metrics are unavailable.');
    }

    int count(String key) => (row[key] as num?)?.toInt() ?? 0;

    return InstitutionalMetrics(
      studentCount: count('student_count'),
      activeLecturerCount: count('active_lecturer_count'),
      activeOfficerCount: count('active_officer_count'),
      courseCount: count('course_count'),
      facultyCount: count('faculty_count'),
      departmentCount: count('department_count'),
      submittedCount: count('submitted_count'),
      awaitingReviewCount: count('awaiting_review_count'),
      rejectedCount: count('rejected_count'),
      approvedCount: count('approved_count'),
      publishedCount: count('published_count'),
    );
  }

  Future<void> generateReport({
    required String reportType,
    required String outputFormat,
  }) async {
    await _client.from('generated_reports').insert({
      'institution_id': await _institutionId(),
      'requested_by': _client.auth.currentUser!.id,
      'report_type': reportType,
      'output_format': outputFormat,
      'configuration': <String, dynamic>{},
    });
  }

  Future<String> _institutionId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Authentication is required.');

    final row = await _client
        .from('users')
        .select('institution_id')
        .eq('id', userId)
        .single();

    final institutionId = row['institution_id'] as String?;
    if (institutionId == null) throw const AuthException('Institution is unavailable.');
    return institutionId;
  }
}
