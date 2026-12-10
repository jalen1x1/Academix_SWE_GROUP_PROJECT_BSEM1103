import 'dotenv/config';
import { randomBytes } from 'node:crypto';
import { createAdminClient, createContextClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const temporaryPassword = randomBytes(18).toString('base64url') + 'Aa1!';
const admin = createAdminClient();

const users = await admin.auth.admin.listUsers({ page: 1, perPage: 200 });
if (users.error) throw new Error(users.error.message);
const user = users.data.users.find((item) => item.email?.toLowerCase() === email);
if (!user) throw new Error(`Auth user not found: ${email}`);

const updated = await admin.auth.admin.updateUserById(user.id, {
  password: temporaryPassword,
  email_confirm: true,
});
if (updated.error) throw new Error(updated.error.message);

const context = createContextClient();
const signedIn = await context.auth.signInWithPassword({
  email,
  password: temporaryPassword,
});
if (signedIn.error) throw new Error(`Password verification failed: ${signedIn.error.message}`);

await context.auth.signOut({ scope: 'local' });
console.log(`Temporary password set and verified for ${email}: ${temporaryPassword}`);
