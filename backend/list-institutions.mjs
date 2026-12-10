import 'dotenv/config';
import { createAdminClient } from '@supabase/server/core';

const admin = createAdminClient();
const { data, error } = await admin
  .from('institutions')
  .select('id, code, name, is_active')
  .order('code');

if (error) throw new Error(error.message);
for (const institution of data ?? []) {
  console.log(`${institution.code}\t${institution.name}\t${institution.id}\t${institution.is_active ? 'active' : 'inactive'}`);
}
