import 'package:edutrack/features/at_risk/domain/at_risk_classifier.dart';
import 'package:edutrack/features/degree_audit/domain/degree_audit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('at-risk classifier explains escalation from evidence', () {
    const classifier = AtRiskClassifier();

    final medium = classifier.classify(const [
      AtRiskEvidence(indicator: 'failed_courses', value: 2, threshold: 1),
      AtRiskEvidence(indicator: 'missing_scores', value: 2, threshold: 1),
    ]);

    expect(medium, AtRiskLevel.critical);
  });

  test('degree audit requires minimum CGPA and credits', () {
    const audit = DegreeAuditResult(
      minimumCgpa: 2,
      actualCgpa: 1.8,
      requiredCredits: 120,
      completedCredits: 120,
      requirements: [
        DegreeRequirementResult(name: 'Core', requiredCredits: 60, completedCredits: 60),
      ],
    );

    expect(audit.isEligible, isFalse);
  });

  test('degree audit passes complete institutional requirements', () {
    const audit = DegreeAuditResult(
      minimumCgpa: 2,
      actualCgpa: 3,
      requiredCredits: 120,
      completedCredits: 120,
      requirements: [
        DegreeRequirementResult(name: 'Core', requiredCredits: 60, completedCredits: 60),
        DegreeRequirementResult(name: 'Elective', requiredCredits: 30, completedCredits: 30),
      ],
    );

    expect(audit.isEligible, isTrue);
  });
}
