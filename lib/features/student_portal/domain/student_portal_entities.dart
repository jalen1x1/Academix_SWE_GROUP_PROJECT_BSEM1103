class PublishedCourseResult {
  const PublishedCourseResult({
    required this.resultId,
    required this.courseId,
    required this.courseCode,
    required this.courseTitle,
    required this.creditUnits,
    required this.sessionName,
    required this.semesterName,
    required this.percentage,
    required this.letterGrade,
    required this.gradePoint,
    required this.publishedAt,
  });

  final String resultId;
  final String courseId;
  final String courseCode;
  final String courseTitle;
  final double creditUnits;
  final String sessionName;
  final String semesterName;
  final double? percentage;
  final String? letterGrade;
  final double? gradePoint;
  final DateTime publishedAt;
}

class StudentProfileSummary {
  const StudentProfileSummary({
    required this.studentId,
    required this.fullName,
    required this.status,
  });

  final String studentId;
  final String fullName;
  final String status;
}
