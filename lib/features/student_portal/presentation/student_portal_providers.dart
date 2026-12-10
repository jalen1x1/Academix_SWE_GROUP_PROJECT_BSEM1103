import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/student_portal_repository.dart';
import '../domain/student_portal_entities.dart';

final studentPortalRepositoryProvider = Provider<StudentPortalRepository>((ref) {
  return StudentPortalRepository(Supabase.instance.client);
});

final studentProfileProvider = FutureProvider<StudentProfileSummary>((ref) {
  return ref.watch(studentPortalRepositoryProvider).getProfile();
});

final institutionPublishedResultsProvider = FutureProvider<List<PublishedCourseResult>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).listInstitutionPublishedResults();
});

final publishedResultsProvider = FutureProvider<List<PublishedCourseResult>>((ref) {
  return ref.watch(studentPortalRepositoryProvider).listPublishedResults();
});
