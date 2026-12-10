import 'dashboard_role.dart';

class DashboardIdentity {
  const DashboardIdentity({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.institutionId,
    required this.institutionName,
    required this.roles,
  });

  final String userId;
  final String displayName;
  final String email;
  final String institutionId;
  final String institutionName;
  final List<DashboardRole> roles;
}

class DashboardCourse {
  const DashboardCourse({
    required this.code,
    required this.title,
    required this.credits,
    this.session,
    this.semester,
    this.courseId,
    this.sessionId,
    this.semesterId,
  });

  final String code;
  final String title;
  final num credits;
  final String? session;
  final String? semester;
  final String? courseId;
  final String? sessionId;
  final String? semesterId;
}

class DashboardStudent {
  const DashboardStudent({
    required this.studentId,
    required this.name,
    required this.status,
  });

  final String studentId;
  final String name;
  final String status;
}

abstract interface class DashboardRepository {
  Future<DashboardIdentity> loadIdentity();
  Future<List<DashboardCourse>> loadCourses(
    DashboardIdentity identity,
    DashboardRole role,
  );
  Future<List<DashboardStudent>> loadStudents(DashboardIdentity identity);
  Future<void> signOut();
}
