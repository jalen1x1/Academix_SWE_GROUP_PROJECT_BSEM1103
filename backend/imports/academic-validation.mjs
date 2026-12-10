const requiredCollections = ['departments', 'students', 'lecturers', 'courses', 'registrations'];
const allowedStudentStatuses = new Set(['active', 'suspended', 'graduated', 'withdrawn', 'deferred']);
const allowedRegistrationStatuses = new Set(['registered', 'completed', 'dropped']);
const allowedGrades = new Set(['A+', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'F']);
const uuidPattern = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function validateAcademicImport(source, mapping = {}) {
  const errors = [];
  const warnings = [];
  const addError = (code, detail) => errors.push({ code, detail });
  const addWarning = (code, detail) => warnings.push({ code, detail });
  const checkUuid = (value, missingCode, detail) => {
    if (!value) addError(missingCode, detail);
    else if (typeof value !== 'string' || !uuidPattern.test(value)) addError('invalid_mapping_uuid', detail);
  };

  for (const collection of requiredCollections) {
    if (!Array.isArray(source?.[collection])) addError('missing_collection', collection);
  }
  if (errors.length) return { errors, warnings, counts: {} };

  const counts = Object.fromEntries(requiredCollections.map((name) => [name, source[name].length]));
  const ids = {};
  for (const collection of requiredCollections) {
    ids[collection] = new Set();
    for (const record of source[collection]) {
      if (record.id == null || ids[collection].has(record.id)) {
        addError('duplicate_or_missing_id', collection);
      }
      ids[collection].add(record.id);
    }
  }

  checkUuid(mapping.institutionId, 'missing_institution_mapping', 'institutionId');
  if (mapping.creditHoursAreCreditUnits !== true) {
    addError('credit_unit_confirmation_required', 'creditHoursAreCreditUnits');
  }
  if (mapping.confirmGeneratedIdentifiers !== true) {
    addError('generated_identifier_confirmation_required', 'student and staff numbers');
  }
  const checkUnique = (collection, field) => {
    const seen = new Set();
    for (const record of source[collection]) {
      const value = typeof record[field] === 'string' ? record[field].trim().toLowerCase() : '';
      if (!value || seen.has(value)) addError('duplicate_or_missing_identifier', `${collection}.${field}`);
      seen.add(value);
    }
  };
  checkUnique('departments', 'code');
  checkUnique('students', 'number');
  checkUnique('students', 'email');
  checkUnique('lecturers', 'number');
  checkUnique('lecturers', 'email');
  checkUnique('courses', 'code');
  for (const department of source.departments) {
    checkUuid(mapping.facultyByDepartment?.[department.code], 'missing_faculty_mapping', department.code);
  }
  for (const student of source.students) {
    if (!ids.departments.has(student.departmentId)) addError('unknown_department', `student ${student.id}`);
    checkUuid(mapping.programmeByStudent?.[student.number], 'missing_programme_mapping', student.number);
    checkUuid(mapping.levelByStudentYear?.[String(student.yearOfStudy)], 'missing_student_level_mapping', String(student.yearOfStudy));
    if (!allowedStudentStatuses.has(String(student.status).toLowerCase())) addError('invalid_student_status', String(student.id));
  }
  for (const lecturer of source.lecturers) {
    if (!ids.departments.has(lecturer.departmentId)) addError('unknown_department', `lecturer ${lecturer.id}`);
  }
  const courseById = new Map(source.courses.map((course) => [course.id, course]));
  for (const course of source.courses) {
    if (!ids.departments.has(course.departmentId)) addError('unknown_department', `course ${course.id}`);
    if (!ids.lecturers.has(course.lecturerId)) addError('unknown_lecturer', `course ${course.id}`);
    if (typeof course.creditHours !== 'number' || !Number.isFinite(course.creditHours) || course.creditHours <= 0) {
      addError('invalid_credit_hours', String(course.id));
    }
    checkUuid(mapping.semesterByName?.[course.semester], 'missing_semester_mapping', String(course.semester));
    checkUuid(mapping.levelByCourseLevel?.[String(course.level)], 'missing_course_level_mapping', String(course.level));
  }
  const registrationKeys = new Set();
  const registrationById = new Map(source.registrations.map((registration) => [registration.id, registration]));
  for (const registration of source.registrations) {
    if (!ids.students.has(registration.studentId)) addError('unknown_student', `registration ${registration.id}`);
    const course = courseById.get(registration.courseId);
    if (!course) addError('unknown_course', `registration ${registration.id}`);
    checkUuid(mapping.semesterByName?.[registration.semester], 'missing_semester_mapping', String(registration.semester));
    checkUuid(mapping.sessionByName?.[registration.academicYear], 'missing_session_mapping', String(registration.academicYear));
    if (!allowedRegistrationStatuses.has(String(registration.status).toLowerCase())) addError('invalid_registration_status', String(registration.id));
    if (String(registration.status).toLowerCase() === 'dropped' && mapping.droppedStatus !== 'withdrawn') {
      addError('dropped_status_confirmation_required', String(registration.id));
    }
    const resolvedSemester = course && mapping.semesterMismatchResolution?.[String(registration.id)] === 'course'
      ? course.semester : registration.semester;
    const key = [registration.studentId, registration.courseId, resolvedSemester, registration.academicYear].join('|');
    if (registrationKeys.has(key)) addError('duplicate_registration', String(registration.id));
    registrationKeys.add(key);
    if (course && course.semester !== registration.semester) {
      addWarning('semester_mismatch', String(registration.id));
      if (!['registration', 'course'].includes(mapping.semesterMismatchResolution?.[String(registration.id)])) {
        addError('semester_mismatch_confirmation_required', String(registration.id));
      }
    }
    if (registration.grade != null && registration.grade !== '') {
      addWarning('grade_not_imported', String(registration.id));
      if (!allowedGrades.has(registration.grade)) addError('unsupported_source_grade', String(registration.id));
    }
  }

  if (source.registrationAudit != null && !Array.isArray(source.registrationAudit)) {
    addError('invalid_audit_collection', 'registrationAudit');
  } else if (source.registrationAudit?.length) {
    counts.registrationAudit = source.registrationAudit.length;
    const latestAudit = new Map();
    for (const entry of source.registrationAudit) {
      const current = latestAudit.get(entry.registrationId);
      if (!current || String(entry.date) > String(current.date)) latestAudit.set(entry.registrationId, entry);
    }
    for (const [registrationId, entry] of latestAudit) {
      if (entry.action === 'DELETE' && registrationById.has(registrationId)) {
        addWarning('audit_delete_conflicts_with_registration', String(registrationId));
        if (!['retain', 'omit'].includes(mapping.auditDeleteResolution?.[String(registrationId)])) {
          addError('audit_delete_resolution_required', String(registrationId));
        }
      }
    }
    addWarning('audit_history_not_imported', 'Historical actor identities and timestamps require separate verification.');
  }

  addWarning('target_database_not_checked', 'Offline preflight does not verify destination UUIDs or existing records.');
  addWarning('lecturer_assignments_not_prepared', 'Source lecturer assignments do not specify an academic session.');
  addWarning('unsupported_source_fields', 'Some source fields and registration audit records require a separate mapping.');

  return { errors, warnings, counts };
}