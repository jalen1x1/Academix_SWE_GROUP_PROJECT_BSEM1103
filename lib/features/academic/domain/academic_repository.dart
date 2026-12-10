import 'academic_entities.dart';

abstract interface class AcademicRepository {
  Future<String> getCurrentInstitutionId();
  Future<List<DepartmentSummary>> listDepartments();
  Future<List<ProgrammeSummary>> listProgrammes();
  Future<ProgrammeSummary> createProgramme({
    required String departmentId,
    required String code,
    required String name,
  });
  Future<List<CourseSummary>> listCourses();
  Future<CourseSummary> createCourse({
    required String departmentId,
    required String? programmeId,
    required String code,
    required String title,
    required double creditUnits,
  });
}
