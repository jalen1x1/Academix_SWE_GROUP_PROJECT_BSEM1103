import 'dotenv/config';
import { createAdminClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const institutionCode = 'LUCT-001';
const institutionName = 'Limkokwing University of Creative Technology';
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
}

const institutionRow = getData(institution, 'Create or read institution');

const authUsers = await admin.auth.admin.listUsers({ page: 1, perPage: 200 });
if (authUsers.error) throw new Error(authUsers.error.message);
const authUser = authUsers.data.users.find((user) => user.email?.toLowerCase() === email);
if (!authUser) throw new Error('Auth account not found.');

getData(await admin.from('users').upsert({
  id: authUser.id,
  institution_id: institutionRow.id,
  identifier: email,
  email,
  display_name: 'Rayan Turay',
}, { onConflict: 'id' }), 'Set administrator profile');

const roleRows = getData(await admin
  .from('roles')
  .select('id,name')
  .eq('name', 'system_administrator')
  .limit(1), 'Read administrator role');

if (roleRows.length !== 1) throw new Error('system_administrator role is missing.');

getData(await admin.from('user_roles').upsert({
  user_id: authUser.id,
  role_id: roleRows[0].id,
  institution_id: institutionRow.id,
  is_active: true,
}, { onConflict: 'user_id,role_id,institution_id' }), 'Assign administrator role');

console.log(`Assigned system_administrator to ${email}`);
console.log(`Institution ${institutionCode}: ${institutionRow.id}`);
