enum AtRiskLevel { low, medium, high, critical }

class AtRiskEvidence {
  const AtRiskEvidence({
    required this.indicator,
    required this.value,
    required this.threshold,
  });

  final String indicator;
  final double value;
  final double threshold;
}

class AtRiskClassifier {
  const AtRiskClassifier();

  AtRiskLevel classify(List<AtRiskEvidence> evidence) {
    if (evidence.isEmpty) return AtRiskLevel.low;

    var exceededCount = 0;
    var severeCount = 0;

    for (final item in evidence) {
      if (item.value >= item.threshold) {
        exceededCount++;
        if (item.value >= item.threshold * 2) severeCount++;
      }
    }

    if (severeCount >= 2) return AtRiskLevel.critical;
    if (severeCount == 1 || exceededCount >= 3) return AtRiskLevel.high;
    if (exceededCount >= 2) return AtRiskLevel.medium;
    return AtRiskLevel.low;
  }
}
