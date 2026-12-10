import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/academic_entities.dart';
import '../domain/academic_repository.dart';

class SupabaseAcademicRepository implements AcademicRepository {
  SupabaseAcademicRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> getCurrentInstitutionId() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('Authentication is required.');
    }

    final row = await _client
        .from('users')
        .select('institution_id')
        .eq('id', userId)
        .maybeSingle();

    final institutionId = row?['institution_id'] as String?;
    if (institutionId == null || institutionId.isEmpty) {
      throw const AuthException('No institution is assigned to this account.');
    }
    return institutionId;
  }

  @override
  Future<List<DepartmentSummary>> listDepartments() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('departments')
        .select('id, code, name')
        .eq('institution_id', institutionId)
        .eq('is_active', true)
        .order('name');

    return rows
        .map((row) => DepartmentSummary(
              id: row['id'] as String,
              code: row['code'] as String,
              name: row['name'] as String,
            ))
        .toList();
  }

  @override
  Future<List<ProgrammeSummary>> listProgrammes() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('programmes')
        .select('id, code, name')
        .eq('institution_id', institutionId)
        .eq('is_active', true)
        .order('name');

    return rows
        .map(
          (row) => ProgrammeSummary(
            id: row['id'] as String,
            code: row['code'] as String,
            name: row['name'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<ProgrammeSummary> createProgramme({
    required String departmentId,
    required String code,
    required String name,
  }) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client
        .from('programmes')
        .insert({
          'institution_id': institutionId,
          'department_id': departmentId,
          'code': code.trim().toUpperCase(),
          'name': name.trim(),
        })
        .select('id, code, name')
        .single();

    return ProgrammeSummary(
      id: row['id'] as String,
      code: row['code'] as String,
      name: row['name'] as String,
    );
  }

  @override
  Future<List<CourseSummary>> listCourses() async {
    final institutionId = await getCurrentInstitutionId();
    final rows = await _client
        .from('courses')
        .select('id, code, title, credit_units, status')
        .eq('institution_id', institutionId)
        .order('code');

    return rows
        .map(
          (row) => CourseSummary(
            id: row['id'] as String,
            code: row['code'] as String,
            title: row['title'] as String,
            creditUnits: (row['credit_units'] as num).toDouble(),
            status: row['status'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<CourseSummary> createCourse({
    required String departmentId,
    required String? programmeId,
    required String code,
    required String title,
    required double creditUnits,
  }) async {
    final institutionId = await getCurrentInstitutionId();
    final row = await _client
        .from('courses')
        .insert({
          'institution_id': institutionId,
          'department_id': departmentId,
          'programme_id': programmeId,
          'code': code.trim().toUpperCase(),
          'title': title.trim(),
          'credit_units': creditUnits,
        })
        .select('id, code, title, credit_units, status')
        .single();

    return CourseSummary(
      id: row['id'] as String,
      code: row['code'] as String,
      title: row['title'] as String,
      creditUnits: (row['credit_units'] as num).toDouble(),
      status: row['status'] as String,
    );
  }
}
