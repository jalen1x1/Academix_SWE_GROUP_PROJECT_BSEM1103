import 'package:edutrack/features/dashboard/domain/dashboard_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognizes only configured role names', () {
    expect(
      DashboardRole.fromDatabase('system_administrator'),
      DashboardRole.administrator,
    );
    expect(
      DashboardRole.fromDatabase('examination_officer'),
      DashboardRole.examinationOfficer,
    );
    expect(DashboardRole.fromDatabase('lecturer'), DashboardRole.lecturer);
    expect(DashboardRole.fromDatabase('student'), DashboardRole.student);
    expect(DashboardRole.fromDatabase('unknown'), isNull);
  });

  test(
    'only authorized roles have review or student administration navigation',
    () {
      expect(
        DashboardRole.student.sections,
        isNot(contains(DashboardSection.review)),
      );
      expect(
        DashboardRole.lecturer.sections,
        isNot(contains(DashboardSection.students)),
      );
      expect(
        DashboardRole.examinationOfficer.sections,
        contains(DashboardSection.review),
      );
      expect(
        DashboardRole.administrator.sections,
        contains(DashboardSection.students),
      );
    },
  );

  test('restricted routes require their matching role', () {
    expect(requiredRolesForLocation('/admin/dashboard'), {
      DashboardRole.administrator,
    });
    expect(requiredRolesForLocation('/academic'), {
      DashboardRole.administrator,
    });
    expect(requiredRolesForLocation('/results/review'), {
      DashboardRole.examinationOfficer,
    });
    expect(requiredRolesForLocation('/gradebook/course/session/semester'), {
      DashboardRole.lecturer,
    });
    expect(requiredRolesForLocation('/student/results'), {
      DashboardRole.student,
    });
    expect(requiredRolesForLocation('/dashboard'), isNull);
  });
}
