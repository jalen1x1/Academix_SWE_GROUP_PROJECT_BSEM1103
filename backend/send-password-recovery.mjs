import 'dotenv/config';
import { createContextClient } from '@supabase/server/core';

const email = 'rayanmartynt@gmail.com';
const redirectTo = 'http://localhost:3000/reset-password';
const client = createContextClient();

const result = await client.auth.resetPasswordForEmail(email, { redirectTo });
if (result.error) throw new Error(result.error.message);

console.log(`Recovery email sent to ${email}`);
