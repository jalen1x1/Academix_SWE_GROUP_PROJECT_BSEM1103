import 'dotenv/config';
import { createAdminClient } from '@supabase/server/core';

const [email, displayName, institutionCode, institutionName] = process.argv.slice(2);
const password = process.env.ADMIN_PASSWORD;

if (!email || !displayName || !institutionCode || !institutionName) {
  throw new Error('Missing administrator or institution arguments.');
}
if (!password) {
  throw new Error('ADMIN_PASSWORD is required.');
}

const admin = createAdminClient();
const getData = (result, operation) => {
  if (result.error) throw new Error(`${operation}: ${result.error.message}`);
  return result.data;
};

let institution = await admin
  .from('institutions')
  .select('id, code, name')
  .eq('code', institutionCode)
  .maybeSingle();
if (institution.error) throw new Error(`Find institution: ${institution.error.message}`);

if (!institution.data) {
  institution = await admin
    .from('institutions')
    .insert({ code: institutionCode, name: institutionName })
    .select('id, code, name')
    .single();
  if (institution.error) throw new Error(`Create institution: ${institution.error.message}`);
}

const institutionRow = institution.data;

let existingUser = await admin
  .from('users')
  .select('id')
  .eq('email', email)
  .maybeSingle();

let authUserId;
if (!existingUser.error && existingUser.data) {
  authUserId = existingUser.data.id;
  const updatedAuth = await admin.auth.admin.updateUserById(authUserId, {
    password,
    email_confirm: true,
    user_metadata: { identifier: email, display_name: displayName },
  });
  if (updatedAuth.error) throw new Error(`Update Auth user: ${updatedAuth.error.message}`);
} else {
  const created = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { identifier: email, display_name: displayName },
  });
  if (created.error) throw new Error(`Create Auth user: ${created.error.message}`);
  authUserId = created.data.user.id;
}

getData(await admin.from('users').upsert({
  id: authUserId,
  institution_id: institutionRow.id,
  identifier: email,
  email,
  display_name: displayName,
}, { onConflict: 'id' }), 'Set administrator profile');

const roleRows = getData(await admin
  .from('roles')
  .select('id,name')
  .eq('name', 'system_administrator')
  .limit(1), 'Read administrator role');

if (roleRows.length !== 1) {
  throw new Error('The system_administrator role is missing. Apply the Phase 3 migration first.');
}

const roleAssignment = await admin.from('user_roles').upsert({
  user_id: authUserId,
  role_id: roleRows[0].id,
  institution_id: institutionRow.id,
  is_active: true,
}, { onConflict: 'user_id,role_id,institution_id' });

if (roleAssignment.error) throw new Error(`Assign administrator role: ${roleAssignment.error.message}`);

console.log(`Administrator ready: ${email} (${institutionRow.code})`);
