import 'gradebook_entities.dart';

abstract interface class GradebookRepository {
  Future<List<GradebookAssessment>> listAssessments({
    required String courseId,
    required String sessionId,
    required String semesterId,
  });

  Future<List<GradebookStudent>> listStudents({
    required String courseId,
    required String sessionId,
    required String semesterId,
  });

  Future<List<GradebookScore>> listScores({
    required String courseId,
    required String sessionId,
    required String semesterId,
  });

  Future<void> deleteScore({required String assessmentId, required String registrationId});
  Future<void> saveScore({
    required String assessmentId,
    required String registrationId,
    required String studentId,
    required String status,
    double? score,
  });
}
