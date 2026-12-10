import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const secretKey = Deno.env.get('SUPABASE_SECRET_KEY') ?? Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    if (!supabaseUrl || !secretKey) {
      throw new Error('Server credentials are not configured.');
    }

    const authorization = request.headers.get('Authorization');
    if (!authorization) throw new Error('Authentication is required.');

    const callerClient = createClient(supabaseUrl, Deno.env.get('SUPABASE_ANON_KEY') ?? secretKey, {
      global: { headers: { Authorization: authorization } },
    });
    const caller = await callerClient.auth.getUser();
    if (caller.error || !caller.data.user) throw new Error('Invalid signed-in administrator.');

    const payload = await request.json();
    const role = payload.role as string;
    const email = String(payload.email ?? '').trim().toLowerCase();
    const password = String(payload.password ?? '');
    const displayName = String(payload.displayName ?? '').trim();

    if (!['student', 'lecturer'].includes(role)) throw new Error('Only student and lecturer accounts can be provisioned.');
    if (!email || !displayName || password.length < 8) {
      throw new Error('Email, display name, and an 8-character password are required.');
    }

    const profile = await callerClient
      .from('users')
      .select('institution_id')
      .eq('id', caller.data.user.id)
      .maybeSingle();
    if (profile.error) throw new Error(profile.error.message);

    const institutionId = profile.data?.institution_id as string | undefined;
    if (!institutionId) throw new Error('The administrator has no institution assignment.');

    const adminRole = await callerClient
      .from('user_roles')
      .select('roles(name)')
      .eq('user_id', caller.data.user.id)
      .eq('institution_id', institutionId)
      .eq('is_active', true);
    if (adminRole.error) throw new Error(adminRole.error.message);

    const isAdmin = (adminRole.data ?? []).some((row) => row.roles?.name === 'system_administrator');
    if (!isAdmin) throw new Error('Only a system administrator can provision accounts.');

    if (role === 'student') {
      const studentId = String(payload.studentId ?? '').trim().toUpperCase();
      const firstName = String(payload.firstName ?? '').trim();
      const lastName = String(payload.lastName ?? '').trim();
      const admissionYear = Number(payload.admissionYear);
      if (!studentId || !firstName || !lastName || !payload.departmentId || !payload.programmeId || !Number.isInteger(admissionYear)) {
        throw new Error('Student ID, names, department, programme, and admission year are required.');
      }

      const department = await callerClient
        .from('departments')
        .select('id')
        .eq('id', payload.departmentId)
        .eq('institution_id', institutionId)
        .maybeSingle();
      if (department.error) throw new Error(department.error.message);
      if (!department.data) throw new Error('The selected department does not belong to this institution.');

      const programme = await callerClient
        .from('programmes')
        .select('id')
        .eq('id', payload.programmeId)
        .eq('department_id', payload.departmentId)
        .eq('institution_id', institutionId)
        .maybeSingle();
      if (programme.error) throw new Error(programme.error.message);
      if (!programme.data) throw new Error('The selected programme does not belong to the department and institution.');
    } else {
      const staffId = String(payload.staffId ?? '').trim().toUpperCase();
      const firstName = String(payload.firstName ?? '').trim();
      const lastName = String(payload.lastName ?? '').trim();
      if (!staffId || !firstName || !lastName || !payload.departmentId) {
        throw new Error('Staff ID, names, and department are required.');
      }

      const department = await callerClient
        .from('departments')
        .select('id')
        .eq('id', payload.departmentId)
        .eq('institution_id', institutionId)
        .maybeSingle();
      if (department.error) throw new Error(department.error.message);
      if (!department.data) throw new Error('The selected department does not belong to this institution.');
    }

    const admin = createClient(supabaseUrl, secretKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const created = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { identifier: email, display_name: displayName },
    });
    if (created.error) throw new Error(created.error.message);

    const userId = created.data.user.id;

    try {
      const roleRows = await admin.from('roles').select('id').eq('name', role).single();
      if (roleRows.error) throw new Error(roleRows.error.message);

      const userUpsert = await admin.from('users').upsert({
        id: userId,
        institution_id: institutionId,
        identifier: email,
        display_name: displayName,
        email,
      });
      if (userUpsert.error) throw new Error(userUpsert.error.message);

      const roleUpsert = await admin.from('user_roles').upsert({
        user_id: userId,
        role_id: roleRows.data.id,
        institution_id: institutionId,
        is_active: true,
      }, { onConflict: 'user_id,role_id,institution_id' });
      if (roleUpsert.error) throw new Error(roleUpsert.error.message);

      if (role === 'student') {
        const studentId = String(payload.studentId ?? '').trim().toUpperCase();
        const firstName = String(payload.firstName ?? '').trim();
        const lastName = String(payload.lastName ?? '').trim();
        const admissionYear = Number(payload.admissionYear);
        if (!studentId || !firstName || !lastName || !payload.departmentId || !payload.programmeId || !Number.isInteger(admissionYear)) {
          throw new Error('Student ID, names, department, programme, and admission year are required.');
        }

        const student = await admin.from('students').insert({
          user_id: userId,
          institution_id: institutionId,
          student_id: studentId,
          first_name: firstName,
          last_name: lastName,
          department_id: payload.departmentId,
          programme_id: payload.programmeId,
          admission_year: admissionYear,
          email,
        }).select('id').single();
        if (student.error) throw new Error(student.error.message);
      } else {
        const staffId = String(payload.staffId ?? '').trim().toUpperCase();
        const firstName = String(payload.firstName ?? '').trim();
        const lastName = String(payload.lastName ?? '').trim();
        if (!staffId || !firstName || !lastName || !payload.departmentId) {
          throw new Error('Staff ID, names, and department are required.');
        }

        const lecturer = await admin.from('lecturers').insert({
          user_id: userId,
          institution_id: institutionId,
          staff_id: staffId,
          first_name: firstName,
          last_name: lastName,
          department_id: payload.departmentId,
          email,
        }).select('id').single();
        if (lecturer.error) throw new Error(lecturer.error.message);
      }
    } catch (error) {
      await admin.auth.admin.deleteUser(userId);
      throw error;
    }

    return new Response(JSON.stringify({ success: true, userId }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (error) {
    return new Response(JSON.stringify({ error: error instanceof Error ? error.message : 'Provisioning failed.' }), {
      status: 400,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
