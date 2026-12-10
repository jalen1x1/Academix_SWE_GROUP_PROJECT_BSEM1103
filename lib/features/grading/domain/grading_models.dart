enum ScoreStatus {
  missing,
  numerical,
  dna,
  dns,
  gns,
}

class AssessmentScore {
  const AssessmentScore({
    required this.assessmentId,
    required this.status,
    this.score,
  });

  final String assessmentId;
  final ScoreStatus status;
  final double? score;
}

class AssessmentWeight {
  const AssessmentWeight({
    required this.assessmentId,
    required this.maximumScore,
    required this.weightPercentage,
  });

  final String assessmentId;
  final double maximumScore;
  final double weightPercentage;
}

class GradeBoundary {
  const GradeBoundary({
    required this.minimumPercentage,
    required this.maximumPercentage,
    required this.letterGrade,
    required this.gradePoint,
    required this.isPass,
  });

  final double minimumPercentage;
  final double maximumPercentage;
  final double gradePoint;
  final String letterGrade;
  final bool isPass;
}

class GradeResult {
  const GradeResult({
    required this.percentage,
    required this.letterGrade,
    required this.gradePoint,
    required this.isPass,
  });

  final double percentage;
  final double gradePoint;
  final String letterGrade;
  final bool isPass;
}

class GpaCourse {
  const GpaCourse({
    required this.creditUnits,
    required this.status,
    this.gradePoint,
  });

  final double creditUnits;
  final ScoreStatus status;
  final double? gradePoint;
}

class GpaResult {
  const GpaResult({
    required this.gpa,
    required this.includedCredits,
  });

  final double gpa;
  final double includedCredits;
}
