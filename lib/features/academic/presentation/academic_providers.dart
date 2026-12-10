import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_academic_repository.dart';
import '../domain/academic_entities.dart';
import '../domain/academic_repository.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  return SupabaseAcademicRepository(Supabase.instance.client);
});

final departmentsProvider = FutureProvider<List<DepartmentSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listDepartments();
});

final programmesProvider = FutureProvider<List<ProgrammeSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listProgrammes();
});

final coursesProvider = FutureProvider<List<CourseSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listCourses();
});
