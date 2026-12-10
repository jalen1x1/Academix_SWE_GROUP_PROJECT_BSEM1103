import 'grading_models.dart';

class GradingEngine {
  const GradingEngine({
    required this.boundaries,
  });

  final List<GradeBoundary> boundaries;

  double calculateWeightedPercentage({
    required List<AssessmentWeight> weights,
    required List<AssessmentScore> scores,
  }) {
    final totalWeight = weights.fold<double>(
      0,
      (total, weight) => total + weight.weightPercentage,
    );

    if ((totalWeight - 100).abs() > 0.001) {
      throw ArgumentError('Assessment weights must equal 100%.');
    }

    if (weights.isEmpty) {
      throw ArgumentError('At least one assessment is required.');
    }

    var weightedTotal = 0.0;
    for (final weight in weights) {
      AssessmentScore? score;
      for (final candidate in scores) {
        if (candidate.assessmentId == weight.assessmentId) {
          score = candidate;
          break;
        }
      }

      if (score == null || score.status != ScoreStatus.numerical || score.score == null) {
        throw ArgumentError('All numerical assessment scores are required.');
      }
      if (score.score! < 0 || score.score! > weight.maximumScore) {
        throw ArgumentError('A score exceeds its assessment maximum.');
      }

      final normalized = score.score! / weight.maximumScore * 100;
      weightedTotal += normalized * weight.weightPercentage / 100;
    }

    return weightedTotal;
  }

  GradeResult gradePercentage(double percentage) {
    if (percentage < 0 || percentage > 100) {
      throw ArgumentError('Percentage must be between 0 and 100.');
    }

    final ordered = [...boundaries]
      ..sort((a, b) => b.minimumPercentage.compareTo(a.minimumPercentage));

    for (final boundary in ordered) {
      if (percentage >= boundary.minimumPercentage &&
          percentage <= boundary.maximumPercentage) {
        return GradeResult(
          percentage: percentage,
          letterGrade: boundary.letterGrade,
          gradePoint: boundary.gradePoint,
          isPass: boundary.isPass,
        );
      }
    }

    throw ArgumentError('No configured grade boundary includes this percentage.');
  }

  GpaResult calculateGpa(List<GpaCourse> courses) {
    var includedCredits = 0.0;
    var qualityPoints = 0.0;

    for (final course in courses) {
      if (course.status == ScoreStatus.gns ||
          course.status == ScoreStatus.missing) {
        continue;
      }

      if (course.status == ScoreStatus.dna || course.status == ScoreStatus.dns) {
        continue;
      }

      if (course.gradePoint == null) {
        throw ArgumentError('Numerical courses require a configured grade point.');
      }

      includedCredits += course.creditUnits;
      qualityPoints += course.creditUnits * course.gradePoint!;
    }

    if (includedCredits == 0) {
      return const GpaResult(gpa: 0, includedCredits: 0);
    }

    return GpaResult(
      gpa: qualityPoints / includedCredits,
      includedCredits: includedCredits,
    );
  }
}
