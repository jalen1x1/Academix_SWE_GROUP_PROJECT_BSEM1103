enum DashboardRole {
  administrator('system_administrator', 'Administrator'),
  examinationOfficer('examination_officer', 'Examination officer'),
  lecturer('lecturer', 'Lecturer'),
  student('student', 'Student');

  const DashboardRole(this.databaseName, this.label);

  final String databaseName;
  final String label;

  static DashboardRole? fromDatabase(String name) {
    for (final role in values) {
      if (role.databaseName == name) return role;
    }
    return null;
  }
}

enum DashboardSection { home, courses, students, review, results, profile }

Set<DashboardRole>? requiredRolesForLocation(String location) {
  if (location == '/academic' || location.startsWith('/admin/')) {
    return {DashboardRole.administrator};
  }
  if (location == '/results/review') {
    return {DashboardRole.examinationOfficer};
  }
  if (location.startsWith('/gradebook/')) {
    return {DashboardRole.lecturer};
  }
  if (location.startsWith('/student/')) {
    return {DashboardRole.student};
  }
  return null;
}

extension DashboardRoleSections on DashboardRole {
  List<DashboardSection> get sections => switch (this) {
    DashboardRole.administrator => const [
      DashboardSection.home,
      DashboardSection.students,
      DashboardSection.courses,
      DashboardSection.profile,
    ],
    DashboardRole.examinationOfficer => const [
      DashboardSection.home,
      DashboardSection.review,
      DashboardSection.students,
      DashboardSection.profile,
    ],
    DashboardRole.lecturer => const [
      DashboardSection.home,
      DashboardSection.courses,
      DashboardSection.profile,
    ],
    DashboardRole.student => const [
      DashboardSection.home,
      DashboardSection.courses,
      DashboardSection.results,
      DashboardSection.profile,
    ],
  };
}
