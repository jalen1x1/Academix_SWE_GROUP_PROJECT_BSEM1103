import 'package:edutrack/features/grading/domain/grading_engine.dart';
import 'package:edutrack/features/grading/domain/grading_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const boundaries = <GradeBoundary>[
    GradeBoundary(
      minimumPercentage: 70,
      maximumPercentage: 100,
      letterGrade: 'A',
      gradePoint: 5,
      isPass: true,
    ),
    GradeBoundary(
      minimumPercentage: 60,
      maximumPercentage: 69.99,
      letterGrade: 'B',
      gradePoint: 4,
      isPass: true,
    ),
    GradeBoundary(
      minimumPercentage: 50,
      maximumPercentage: 59.99,
      letterGrade: 'C',
      gradePoint: 3,
      isPass: true,
    ),
    GradeBoundary(
      minimumPercentage: 0,
      maximumPercentage: 49.99,
      letterGrade: 'F',
      gradePoint: 0,
      isPass: false,
    ),
  ];

  test('calculates weighted percentage', () {
    const engine = GradingEngine(boundaries: boundaries);
    final percentage = engine.calculateWeightedPercentage(
      weights: const [
        AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 20,
          weightPercentage: 20,
        ),
        AssessmentWeight(
          assessmentId: 'exam',
          maximumScore: 80,
          weightPercentage: 80,
        ),
      ],
      scores: const [
        AssessmentScore(
          assessmentId: 'test',
          status: ScoreStatus.numerical,
          score: 16,
        ),
        AssessmentScore(
          assessmentId: 'exam',
          status: ScoreStatus.numerical,
          score: 64,
        ),
      ],
    );

    expect(percentage, 80);
  });

  test('rejects weights not totaling 100', () {
    const engine = GradingEngine(boundaries: boundaries);

    expect(
      () => engine.calculateWeightedPercentage(
        weights: const [
          AssessmentWeight(
            assessmentId: 'test',
            maximumScore: 20,
            weightPercentage: 20,
          ),
        ],
        scores: const [
          AssessmentScore(
            assessmentId: 'test',
            status: ScoreStatus.numerical,
            score: 16,
          ),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('rejects invalid and duplicate assessment configuration', () {
    const engine = GradingEngine(boundaries: boundaries);
    for (final weights in <List<AssessmentWeight>>[
      [
        const AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 0,
          weightPercentage: 100,
        ),
      ],
      [
        const AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 20,
          weightPercentage: double.nan,
        ),
      ],
      [
        const AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 20,
          weightPercentage: 120,
        ),
        const AssessmentWeight(
          assessmentId: 'exam',
          maximumScore: 20,
          weightPercentage: -20,
        ),
      ],
      [
        const AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 20,
          weightPercentage: 50,
        ),
        const AssessmentWeight(
          assessmentId: 'test',
          maximumScore: 20,
          weightPercentage: 50,
        ),
      ],
    ]) {
      expect(
        () => engine.calculateWeightedPercentage(
          weights: weights,
          scores: const [],
        ),
        throwsArgumentError,
      );
    }
  });

  test('rejects non-finite and duplicate scores', () {
    const engine = GradingEngine(boundaries: boundaries);
    const weights = [
      AssessmentWeight(
        assessmentId: 'test',
        maximumScore: 20,
        weightPercentage: 100,
      ),
    ];
    for (final scores in <List<AssessmentScore>>[
      [
        const AssessmentScore(
          assessmentId: 'test',
          status: ScoreStatus.numerical,
          score: double.nan,
        ),
      ],
      [
        const AssessmentScore(
          assessmentId: 'test',
          status: ScoreStatus.numerical,
          score: 10,
        ),
        const AssessmentScore(
          assessmentId: 'test',
          status: ScoreStatus.numerical,
          score: 15,
        ),
      ],
    ]) {
      expect(
        () => engine.calculateWeightedPercentage(
          weights: weights,
          scores: scores,
        ),
        throwsArgumentError,
      );
    }
  });

  test('missing score cannot be graded', () {
    const engine = GradingEngine(boundaries: boundaries);

    expect(
      () => engine.calculateWeightedPercentage(
        weights: const [
          AssessmentWeight(
            assessmentId: 'test',
            maximumScore: 20,
            weightPercentage: 100,
          ),
        ],
        scores: const [
          AssessmentScore(assessmentId: 'test', status: ScoreStatus.missing),
        ],
      ),
      throwsArgumentError,
    );
  });

  test('GNS and missing statuses are excluded from GPA', () {
    const engine = GradingEngine(boundaries: boundaries);
    const result = GpaResult(gpa: 0, includedCredits: 0);

    final gpa = engine.calculateGpa(const [
      GpaCourse(creditUnits: 3, status: ScoreStatus.gns),
      GpaCourse(creditUnits: 3, status: ScoreStatus.missing),
    ]);

    expect(gpa.gpa, result.gpa);
    expect(gpa.includedCredits, result.includedCredits);
  });

  test('rejects invalid credits and grade points in GPA', () {
    const engine = GradingEngine(boundaries: boundaries);
    for (final course in <GpaCourse>[
      const GpaCourse(
        creditUnits: -1,
        status: ScoreStatus.numerical,
        gradePoint: 4,
      ),
      const GpaCourse(
        creditUnits: double.nan,
        status: ScoreStatus.numerical,
        gradePoint: 4,
      ),
      const GpaCourse(
        creditUnits: 3,
        status: ScoreStatus.numerical,
        gradePoint: double.infinity,
      ),
      const GpaCourse(
        creditUnits: 3,
        status: ScoreStatus.numerical,
        gradePoint: -1,
      ),
    ]) {
      expect(() => engine.calculateGpa([course]), throwsArgumentError);
    }
  });

  test('DNA and DNS are excluded until institution policy is supplied', () {
    const engine = GradingEngine(boundaries: boundaries);
    final gpa = engine.calculateGpa(const [
      GpaCourse(creditUnits: 3, status: ScoreStatus.dna),
      GpaCourse(creditUnits: 3, status: ScoreStatus.dns),
    ]);

    expect(gpa.includedCredits, 0);
  });
}
