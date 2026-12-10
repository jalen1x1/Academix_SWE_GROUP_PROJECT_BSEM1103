class GradebookAssessment {
  const GradebookAssessment({
    required this.id,
    required this.name,
    required this.type,
    required this.maximumScore,
    required this.weightPercentage,
  });

  final String id;
  final String name;
  final String type;
  final double maximumScore;
  final double weightPercentage;
}

class GradebookStudent {
  const GradebookStudent({
    required this.registrationId,
    required this.recordId,
    required this.studentId,
    required this.fullName,
  });

  final String registrationId;
  final String recordId;
  final String studentId;
  final String fullName;
}

class GradebookScore {
  const GradebookScore({
    required this.assessmentId,
    required this.registrationId,
    required this.status,
    this.score,
  });

  final String assessmentId;
  final String registrationId;
  final String status;
  final double? score;
}
