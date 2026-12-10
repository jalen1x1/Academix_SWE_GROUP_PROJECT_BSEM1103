import 'dotenv/config';
import { createAdminClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const admin = createAdminClient();

const authUsers = await admin.auth.admin.listUsers({ page: 1, perPage: 200 });
if (authUsers.error) throw new Error(authUsers.error.message);
const authUser = authUsers.data.users.find((user) => user.email?.toLowerCase() === email);
if (!authUser) {
  console.log('AUTH_USER=missing');
  process.exit(0);
}
console.log(`AUTH_USER=${authUser.id}`);
console.log(`EMAIL_CONFIRMED=${Boolean(authUser.email_confirmed_at)}`);

const profile = await admin
  .from('users')
  .select('id, institution_id, identifier, display_name, email')
  .eq('id', authUser.id)
  .maybeSingle();
if (profile.error) throw new Error(profile.error.message);
console.log(`PROFILE=${profile.data ? 'present' : 'missing'}`);

const roles = await admin
  .from('user_roles')
  .select('is_active, institution_id, roles(name)')
  .eq('user_id', authUser.id);
if (roles.error) throw new Error(roles.error.message);
for (const role of roles.data ?? []) {
  console.log(`ROLE=${role.roles?.name ?? 'unknown'}|ACTIVE=${role.is_active}|INSTITUTION=${role.institution_id}`);
}
