import 'package:edutrack/features/dashboard/domain/dashboard_data.dart';
import 'package:edutrack/features/dashboard/domain/dashboard_role.dart';
import 'package:edutrack/features/dashboard/presentation/dashboard_providers.dart';
import 'package:edutrack/features/dashboard/presentation/dashboard_screen.dart';
import 'package:edutrack/features/results/presentation/result_workflow_providers.dart';
import 'package:edutrack/features/student_portal/presentation/student_portal_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository(
    this.role, {
    this.failCourses = false,
    this.additionalRole,
  });

  final DashboardRole role;
  final bool failCourses;
  final DashboardRole? additionalRole;

  @override
  Future<DashboardIdentity> loadIdentity() async => DashboardIdentity(
    userId: 'user-id',
    displayName: 'Account User',
    email: 'account@example.invalid',
    institutionId: 'institution-id',
    institutionName: 'Example Institution',
    roles: [role, ?additionalRole],
  );

  @override
  Future<List<DashboardCourse>> loadCourses(
    DashboardIdentity identity,
    DashboardRole role,
  ) async {
    if (failCourses) throw StateError('unavailable');
    return const [];
  }

  @override
  Future<List<DashboardStudent>> loadStudents(
    DashboardIdentity identity,
  ) async => const [
    DashboardStudent(
      studentId: 'STU-001',
      name: 'Student One',
      status: 'active',
    ),
  ];

  @override
  Future<void> signOut() async {}
}

void main() {
  Future<void> pumpDashboard(
    WidgetTester tester,
    DashboardRole role, {
    bool failCourses = false,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _FakeDashboardRepository(role, failCourses: failCourses),
          ),
          publishedResultsProvider.overrideWith((ref) async => []),
          resultQueueProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final role in DashboardRole.values) {
    testWidgets('${role.label} gets its own dashboard navigation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pumpDashboard(tester, role);

      expect(find.text('Welcome, Account User'), findsOneWidget);
      expect(find.textContaining(role.label), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      final navigation = find.byType(NavigationBar);
      expect(
        find.descendant(of: navigation, matching: find.text('Review')),
        role == DashboardRole.administrator
            ? findsOneWidget
            : findsNothing,
      );
      expect(
        find.descendant(of: navigation, matching: find.text('Students')),
        role == DashboardRole.administrator
            ? findsOneWidget
            : findsNothing,
      );
      expect(
        find.descendant(of: navigation, matching: find.text('Results')),
        role == DashboardRole.student || role == DashboardRole.administrator
            ? findsOneWidget
            : findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('student directory can be searched', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpDashboard(tester, DashboardRole.administrator);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Students'),
      ),
    );
    await tester.pumpAndSettle();
      expect(find.text('Student One'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No matching students.'), findsOneWidget);
  });

  testWidgets('dashboard reports course loading failure', (tester) async {
    await pumpDashboard(tester, DashboardRole.lecturer, failCourses: true);
    expect(find.text('Courses could not be loaded.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('tablet uses a navigation rail', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpDashboard(tester, DashboardRole.student);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small phones show the dashboard without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpDashboard(tester, DashboardRole.student);
      expect(find.text('Welcome, Account User'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('users with multiple roles can switch workspaces', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            _FakeDashboardRepository(
              DashboardRole.student,
              additionalRole: DashboardRole.administrator,
            ),
          ),
          publishedResultsProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Results'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Switch role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrator').last);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Students'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Results'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
