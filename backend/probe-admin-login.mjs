import 'dotenv/config';
import { createContextClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const password = process.env.ADMIN_PASSWORD;
if (!password) throw new Error('ADMIN_PASSWORD is required');

const client = createContextClient();
const result = await client.auth.signInWithPassword({ email, password });
if (result.error) throw new Error(result.error.message);

console.log(`LOGIN_OK=${Boolean(result.data.session)}`);
console.log(`USER_ID=${result.data.user.id}`);
await client.auth.signOut({ scope: 'local' });
