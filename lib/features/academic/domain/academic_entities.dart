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

class FacultySummary {
  const FacultySummary({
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

class StudentSummary {
  const StudentSummary({required this.id, required this.studentId, required this.name});

  final String id;
  final String studentId;
  final String name;
}

class LecturerSummary {
  const LecturerSummary({required this.id, required this.staffId, required this.name, required this.departmentId});

  final String id;
  final String staffId;
  final String name;
  final String departmentId;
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
