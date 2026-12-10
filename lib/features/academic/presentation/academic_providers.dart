import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_academic_repository.dart';
import '../domain/academic_entities.dart';
import '../domain/academic_repository.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  return SupabaseAcademicRepository(Supabase.instance.client);
});

final facultiesProvider = FutureProvider<List<FacultySummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listFaculties();
});

final departmentsProvider = FutureProvider<List<DepartmentSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listDepartments();
});

final programmesProvider = FutureProvider<List<ProgrammeSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listProgrammes();
});

final sessionsProvider = FutureProvider<List<AcademicReference>>((ref) {
  return ref.watch(academicRepositoryProvider).listSessions();
});

final semestersProvider = FutureProvider<List<AcademicReference>>((ref) {
  return ref.watch(academicRepositoryProvider).listSemesters();
});

final studentsProvider = FutureProvider<List<StudentSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listStudents();
});

final lecturersProvider = FutureProvider<List<LecturerSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listLecturers();
});

final coursesProvider = FutureProvider<List<CourseSummary>>((ref) {
  return ref.watch(academicRepositoryProvider).listCourses();
});
