import { randomBytes } from 'node:crypto';
import { writeFile } from 'node:fs/promises';
import { createAdminClient, createContextClient } from '@supabase/server/core';

const suffix = randomBytes(6).toString('hex');
const roles = ['system_administrator', 'examination_officer', 'lecturer', 'student'];
const accounts = roles.map((role) => ({
  role,
  email: `edutrack-${role.replaceAll('_', '-')}-${suffix}@example.com`,
  password: randomBytes(24).toString('base64url'),
}));
const credentialsPath = new URL('.test-accounts.json', import.meta.url);
await writeFile(credentialsPath, JSON.stringify({ accounts }, null, 2), {
  flag: 'wx',
  mode: 0o600,
});

const admin = createAdminClient();
const getData = (result, operation) => {
  if (result.error) throw new Error(`${operation}: ${result.error.message}`);
  return result.data;
};

try {
  const institution = getData(await admin.from('institutions').insert({
    code: `TEST-${suffix}`,
    name: 'EduTrack Test Institution',
  }).select('id').single(), 'Create test institution');
  const faculty = getData(await admin.from('faculties').insert({
    institution_id: institution.id,
    code: `TEST-${suffix}`,
    name: 'Test Faculty',
  }).select('id').single(), 'Create test faculty');
  const department = getData(await admin.from('departments').insert({
    institution_id: institution.id,
    faculty_id: faculty.id,
    code: `TEST-${suffix}`,
    name: 'Test Department',
  }).select('id').single(), 'Create test department');
  const programme = getData(await admin.from('programmes').insert({
    institution_id: institution.id,
    department_id: department.id,
    code: `TEST-${suffix}`,
    name: 'Test Programme',
  }).select('id').single(), 'Create test programme');
  const roleRows = getData(await admin.from('roles').select('id,name').in('name', roles), 'Read roles');
  if (roleRows.length !== roles.length) throw new Error('Required role definitions are missing');

  for (const account of accounts) {
    const user = getData(await admin.auth.admin.createUser({
      email: account.email,
      password: account.password,
      email_confirm: true,
    }), `Create ${account.role}`).user;
    getData(await admin.from('users').upsert({
      id: user.id,
      institution_id: institution.id,
      identifier: account.email,
      email: account.email,
      display_name: `Test ${account.role}`,
    }), `Set ${account.role} profile`);
    getData(await admin.from('user_roles').insert({
      user_id: user.id,
      institution_id: institution.id,
      role_id: roleRows.find((role) => role.name === account.role).id,
    }), `Assign ${account.role} role`);

    if (account.role === 'student') {
      getData(await admin.from('students').insert({
        institution_id: institution.id,
        user_id: user.id,
        student_id: `STU-${suffix}`,
        first_name: 'Test',
        last_name: 'Student',
        email: account.email,
        programme_id: programme.id,
        admission_year: new Date().getUTCFullYear(),
      }), 'Create student record');
    } else if (account.role === 'lecturer') {
      getData(await admin.from('lecturers').insert({
        institution_id: institution.id,
        user_id: user.id,
        staff_id: `LEC-${suffix}`,
        first_name: 'Test',
        last_name: 'Lecturer',
        email: account.email,
        department_id: department.id,
      }), 'Create lecturer record');
    } else if (account.role === 'examination_officer') {
      getData(await admin.from('examination_officers').insert({
        institution_id: institution.id,
        user_id: user.id,
        staff_id: `EXO-${suffix}`,
        first_name: 'Test',
        last_name: 'Officer',
        email: account.email,
      }), 'Create officer record');
    }

    const client = createContextClient();
    const signedIn = getData(await client.auth.signInWithPassword({
      email: account.email,
      password: account.password,
    }), `Verify ${account.role} login`);
    const assignments = getData(await client.from('user_roles').select('role_id,institution_id')
      .eq('user_id', signedIn.user.id), `Verify ${account.role} assignment`);
    if (!assignments.some((assignment) => assignment.role_id === roleRows.find((role) => role.name === account.role).id && assignment.institution_id === institution.id)) {
      throw new Error(`Role assignment verification failed for ${account.role}`);
    }
    await client.auth.signOut({ scope: 'local' });
    console.log(`Created and verified ${account.role} account.`);
  }
  console.log('Credentials saved to backend/.test-accounts.json.');
} catch (error) {
  console.error(`Provisioning stopped: ${error.message}`);
  console.error('Some test records may already exist; do not rerun without inspecting them.');
  process.exitCode = 1;
}