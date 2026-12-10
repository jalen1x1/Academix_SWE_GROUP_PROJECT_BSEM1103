class AcademicReference {
  const AcademicReference({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;
}

class DepartmentSummary {
  const DepartmentSummary({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;
}

class ProgrammeSummary {
  const ProgrammeSummary({
    required this.id,
    required this.code,
    required this.name,
  });

  final String id;
  final String code;
  final String name;
}

class CourseSummary {
  const CourseSummary({
    required this.id,
    required this.code,
    required this.title,
    required this.creditUnits,
    required this.status,
  });

  final String id;
  final String code;
  final String title;
  final double creditUnits;
  final String status;
}
