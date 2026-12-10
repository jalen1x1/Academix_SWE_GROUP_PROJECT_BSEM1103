import 'dotenv/config';
import { createAdminClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const admin = createAdminClient();
const users = await admin.auth.admin.listUsers({ page: 1, perPage: 200 });
if (users.error) throw new Error(users.error.message);
const user = users.data.users.find((item) => item.email?.toLowerCase() === email);

if (!user) {
  console.log('missing');
} else {
  console.log(`confirmed=${Boolean(user.email_confirmed_at)} last_sign_in=${user.last_sign_in_at ?? 'never'}`);
}
