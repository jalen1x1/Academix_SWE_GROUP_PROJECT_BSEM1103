class DegreeRequirementResult {
  const DegreeRequirementResult({
    required this.name,
    required this.requiredCredits,
    required this.completedCredits,
  });

  final String name;
  final double requiredCredits;
  final double completedCredits;

  bool get isSatisfied => completedCredits >= requiredCredits;
}

class DegreeAuditResult {
  const DegreeAuditResult({
    required this.minimumCgpa,
    required this.actualCgpa,
    required this.requiredCredits,
    required this.completedCredits,
    required this.requirements,
  });

  final double minimumCgpa;
  final double actualCgpa;
  final double requiredCredits;
  final double completedCredits;
  final List<DegreeRequirementResult> requirements;

  bool get isEligible {
    if (actualCgpa < minimumCgpa) return false;
    if (completedCredits < requiredCredits) return false;
    return requirements.every((requirement) => requirement.isSatisfied);
  }
}
