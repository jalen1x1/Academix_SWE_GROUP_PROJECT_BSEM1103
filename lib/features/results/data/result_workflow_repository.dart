import 'package:supabase_flutter/supabase_flutter.dart';

class ResultSubmissionSummary {
  const ResultSubmissionSummary({
    required this.id,
    required this.courseId,
    required this.sessionId,
    required this.semesterId,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String courseId;
  final String sessionId;
  final String semesterId;
  final String status;
  final DateTime createdAt;
}

class ResultWorkflowRepository {
  ResultWorkflowRepository(this._client);

  final SupabaseClient _client;

  Future<List<ResultSubmissionSummary>> listQueue() async {
    final rows = await _client
        .from('result_submissions')
        .select('id, course_id, session_id, semester_id, status, created_at')
        .inFilter('status', ['submitted', 'under_review', 'approved', 'rejected'])
        .order('created_at', ascending: false);

    return rows
        .map((row) => ResultSubmissionSummary(
              id: row['id'] as String,
              courseId: row['course_id'] as String,
              sessionId: row['session_id'] as String,
              semesterId: row['semester_id'] as String,
              status: row['status'] as String,
              createdAt: DateTime.parse(row['created_at'] as String),
            ))
        .toList();
  }

  Future<void> transition({
    required String submissionId,
    required String status,
    String? reason,
  }) async {
    await _client.rpc('transition_result_submission', params: {
      'p_submission_id': submissionId,
      'p_to_status': status,
      'p_reason': reason,
    });
  }

  Future<int> publish(String submissionId) async {
    await _client.rpc('create_approved_result_snapshot', params: {
      'p_submission_id': submissionId,
    });
    final count = await _client.rpc('publish_approved_results', params: {
      'p_submission_id': submissionId,
    });
    return count is int ? count : 0;
  }
}
