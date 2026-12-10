import * as supabaseServer from '@supabase/server';
import * as supabaseCore from '@supabase/server/core';

if (typeof supabaseServer.createSupabaseContext !== 'function') {
  throw new Error('Missing @supabase/server createSupabaseContext export');
}

const requiredCoreExports = ['resolveEnv', 'createContextClient', 'createAdminClient', 'verifyAuth'];
const missing = requiredCoreExports.filter((name) => typeof supabaseCore[name] !== 'function');

if (missing.length > 0) {
  throw new Error(`Missing @supabase/server/core exports: ${missing.join(', ')}`);
}

console.log('@supabase/server 1.10.0 verified');
