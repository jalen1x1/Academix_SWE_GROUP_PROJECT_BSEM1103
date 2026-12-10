import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_environment.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/academic/presentation/academic_management_screen.dart';
import '../../features/gradebook/presentation/gradebook_screen.dart';
import '../../features/results/presentation/result_review_queue_screen.dart';
import '../../features/student_portal/presentation/student_dashboard_screen.dart';
import '../../features/student_portal/presentation/published_results_screen.dart';
import '../../features/student_portal/presentation/gpa_what_if_screen.dart';
import '../../features/appeals/presentation/appeal_submission_screen.dart';
import '../../features/analytics/presentation/administrator_dashboard_screen.dart';
import '../../features/reports/presentation/report_queue_screen.dart';
import '../../features/notifications/presentation/notification_center_screen.dart';
import '../../features/notifications/presentation/notification_settings_screen.dart';
import '../../features/authentication/presentation/biometric_unlock_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/dashboard/data/supabase_dashboard_repository.dart';
import '../../features/dashboard/domain/dashboard_role.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final signedIn =
        AppEnvironment.isConfigured &&
        Supabase.instance.client.auth.currentSession != null;
    final splash = state.matchedLocation == '/splash';
    final onboarding = state.matchedLocation == '/onboarding';
    final loggingIn = state.matchedLocation == '/login';

    if (signedIn && (splash || onboarding || loggingIn)) {
      return '/dashboard';
    }
    if (!signedIn && !splash && !onboarding && !loggingIn) {
      return '/login';
    }
    if (signedIn) {
      final requiredRoles = requiredRolesForLocation(state.matchedLocation);
      if (requiredRoles != null) {
        try {
          final identity = await SupabaseDashboardRepository(
            Supabase.instance.client,
          ).loadIdentity();
          if (!identity.roles.any(requiredRoles.contains)) return '/dashboard';
        } catch (_) {
          return '/dashboard';
        }
      }
    }
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/unlock',
      builder: (context, state) => const BiometricUnlockScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationCenterScreen(),
    ),
    GoRoute(
      path: '/notifications/settings',
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/change-password',
      builder: (context, state) => const ResetPasswordScreen(title: 'Change password'),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/admin/reports',
      builder: (context, state) => const ReportQueueScreen(),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdministratorDashboardScreen(),
    ),
    GoRoute(
      path: '/academic',
      builder: (context, state) => AcademicManagementScreen(
        initialAction: state.uri.queryParameters['action'],
      ),
    ),
    GoRoute(
      path: '/student/dashboard',
      builder: (context, state) => const StudentDashboardScreen(),
    ),
    GoRoute(
      path: '/student/gpa',
      builder: (context, state) => const GpaWhatIfScreen(),
    ),
    GoRoute(
      path: '/student/appeals/new',
      builder: (context, state) => const AppealSubmissionScreen(),
    ),
    GoRoute(
      path: '/student/results',
      builder: (context, state) => const PublishedResultsScreen(),
    ),
    GoRoute(
      path: '/results/review',
      builder: (context, state) => const ResultReviewQueueScreen(),
    ),
    GoRoute(
      path: '/gradebook/:courseId/:sessionId/:semesterId',
      builder: (context, state) => GradebookScreen(
        courseId: state.pathParameters['courseId']!,
        sessionId: state.pathParameters['sessionId']!,
        semesterId: state.pathParameters['semesterId']!,
      ),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page unavailable')),
    body: Center(child: Text(state.error?.message ?? 'Unknown route')),
  ),
);
