import assert from 'node:assert/strict';
import test from 'node:test';
import { validateAcademicImport } from '../imports/academic-validation.mjs';

const source = {
  departments: [{ id: 1, code: 'ICT' }],
  students: [{ id: 1001, number: 'STU-1001', email: 'student@example.com', departmentId: 1, yearOfStudy: 2, status: 'Active' }],
  lecturers: [{ id: 2001, number: 'STF-2001', email: 'lecturer@example.com', departmentId: 1 }],
  courses: [{ id: 3001, code: 'ICT101', departmentId: 1, lecturerId: 2001, creditHours: 3, level: 100, semester: 'Second' }],
  registrations: [{ id: 4001, studentId: 1001, courseId: 3001, semester: 'First', academicYear: '2025/2026', status: 'Completed', grade: 'A' }],
};

test('requires explicit institutional mappings and flags semester discrepancies', () => {
  const result = validateAcademicImport(source);
  assert.ok(result.errors.some((issue) => issue.code === 'missing_institution_mapping'));
  assert.ok(result.errors.some((issue) => issue.code === 'missing_programme_mapping'));
  assert.ok(result.errors.some((issue) => issue.code === 'semester_mismatch_confirmation_required'));
  assert.ok(result.warnings.some((issue) => issue.code === 'grade_not_imported'));
});

test('accepts explicit mapping and preserves grade as a warning', () => {
  const result = validateAcademicImport(source, {
    institutionId: '00000000-0000-4000-8000-000000000001',
    creditHoursAreCreditUnits: true,
    confirmGeneratedIdentifiers: true,
    facultyByDepartment: { ICT: '00000000-0000-4000-8000-000000000002' },
    programmeByStudent: { 'STU-1001': '00000000-0000-4000-8000-000000000003' },
    levelByStudentYear: { '2': '00000000-0000-4000-8000-000000000004' },
    levelByCourseLevel: { '100': '00000000-0000-4000-8000-000000000004' },
    semesterByName: { First: '00000000-0000-4000-8000-000000000005', Second: '00000000-0000-4000-8000-000000000006' },
    sessionByName: { '2025/2026': '00000000-0000-4000-8000-000000000007' },
    semesterMismatchResolution: { '4001': 'registration' },
  });
  assert.equal(result.errors.length, 0);
  assert.ok(result.warnings.some((issue) => issue.code === 'grade_not_imported'));
});

test('rejects duplicate registrations and invalid references', () => {
  const duplicate = { ...source, registrations: [source.registrations[0], { ...source.registrations[0], id: 4002, studentId: 9999 }, { ...source.registrations[0], id: 4003 }] };
  const result = validateAcademicImport(duplicate);
  assert.ok(result.errors.some((issue) => issue.code === 'unknown_student'));
  assert.ok(result.errors.some((issue) => issue.code === 'duplicate_registration'));
});

test('requires a decision when the latest audit event deletes a present registration', () => {
  const withAudit = { ...source, registrationAudit: [{ registrationId: 4001, action: 'DELETE', date: '2026-02-03 11:48:06' }] };
  const result = validateAcademicImport(withAudit);
  assert.ok(result.errors.some((issue) => issue.code === 'audit_delete_resolution_required'));
  assert.ok(result.warnings.some((issue) => issue.code === 'audit_history_not_imported'));
});