import 'academic_entities.dart';

abstract interface class AcademicRepository {
  Future<String> getCurrentInstitutionId();
  Future<List<FacultySummary>> listFaculties();
  Future<FacultySummary> createFaculty({required String code, required String name});
  Future<List<DepartmentSummary>> listDepartments();
  Future<DepartmentSummary> createDepartment({required String facultyId, required String code, required String name});
  Future<List<ProgrammeSummary>> listProgrammes();
  Future<ProgrammeSummary> createProgramme({
    required String departmentId,
    required String code,
    required String name,
  });
  Future<List<AcademicReference>> listSessions();
  Future<List<AcademicReference>> listSemesters();
  Future<void> registerStudentCourse({required String studentId, required String courseId, required String sessionId, required String semesterId});
  Future<List<CourseSummary>> listCourses();
  Future<void> registerStudent({required String studentId, required String firstName, required String lastName, required String departmentId, required String programmeId, required int admissionYear, required String email, required String temporaryPassword});
  Future<void> registerLecturer({required String staffId, required String firstName, required String lastName, required String departmentId, required String email, required String temporaryPassword});
  Future<List<StudentSummary>> listStudents();
  Future<List<LecturerSummary>> listLecturers();
  Future<void> assignLecturerCourse({required String lecturerId, required String courseId, required String sessionId, required String semesterId});
  Future<CourseSummary> createCourse({
    required String departmentId,
    required String? programmeId,
    required String code,
    required String title,
    required double creditUnits,
  });
}
