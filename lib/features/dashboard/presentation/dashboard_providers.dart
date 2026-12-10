import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_dashboard_repository.dart';
import '../domain/dashboard_data.dart';
import '../domain/dashboard_role.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return SupabaseDashboardRepository(Supabase.instance.client);
});

final dashboardIdentityProvider = FutureProvider.autoDispose<DashboardIdentity>(
  (ref) {
    return ref.watch(dashboardRepositoryProvider).loadIdentity();
  },
);

final dashboardCoursesProvider = FutureProvider.autoDispose
    .family<List<DashboardCourse>, (DashboardIdentity, DashboardRole)>((
      ref,
      request,
    ) {
      return ref
          .watch(dashboardRepositoryProvider)
          .loadCourses(request.$1, request.$2);
    });

final dashboardStudentsProvider = FutureProvider.autoDispose
    .family<List<DashboardStudent>, DashboardIdentity>((ref, identity) {
      return ref.watch(dashboardRepositoryProvider).loadStudents(identity);
    });
