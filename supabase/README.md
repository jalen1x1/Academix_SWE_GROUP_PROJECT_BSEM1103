# Supabase Setup

## Supabase Server setup

Use `@supabase/server` only in a server runtime or Supabase Edge Function. Do not add it to Flutter, and never bundle `SUPABASE_SECRET_KEY` into the app.

For an external Node backend:

```powershell
npm install @supabase/server
```

On Supabase Edge Functions, `@supabase/server` imports are available directly and do not require npm installation.

Copy [`.env.server.example`](.env.server.example) to `.env.server` for server-only configuration. Use `SUPABASE_SECRET_KEY` only on the backend. Flutter uses `SUPABASE_PUBLISHABLE_KEY` and `SUPABASE_URL`.

Supabase server keys should be installed as backend secrets through the Supabase dashboard or CLI, not committed to the repository.


Academix does not contain production database credentials in its tracked configuration.

Create a Supabase project and configure the Flutter app using Dart define values:

```powershell
flutter run --dart-define=SUPABASE_URL=https://hffucmxhvnpbconbyjtt.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_P-dFfIf-lNDwPpXM63-0Zg_hQm9RnH1
```

Migrations are present, but their deployment status must be reconciled with the connected database before any changes are applied.

## Bootstrap a system administrator

1. In Supabase Dashboard, open **Authentication > Users** and invite the administrator's personal work email. Use only real institutional accounts.
2. In **SQL Editor**, run the block below after replacing the email and institution code. This links the Auth user to the institution and grants the institution-scoped administrator role. Run it once; duplicate role assignments intentionally fail.

```sql
do $$
declare
	v_user_id uuid;
	v_institution_id uuid;
	v_role_id uuid;
begin
	select id into strict v_user_id
	from auth.users
	where lower(email) = lower('admin@your-institution.edu');

	select id into strict v_institution_id
	from public.institutions
	where code = 'YOUR-INSTITUTION-CODE';

	select id into strict v_role_id
	from public.roles
	where name = 'system_administrator';

	update public.users
	set institution_id = v_institution_id
	where id = v_user_id;

	if not found then
		raise exception 'Auth user profile was not created.';
	end if;

	insert into public.user_roles (user_id, role_id, institution_id)
	values (v_user_id, v_role_id, v_institution_id);
end;
$$;
```

The Auth trigger creates the `public.users` profile. The SQL assignment must be performed by a trusted project owner, never from Flutter or user-editable metadata. Keep `SUPABASE_SECRET_KEY` server-side.

## Remove test records

Before production use, review and run [backend/cleanup-test-data.sql](../backend/cleanup-test-data.sql) in the Supabase SQL Editor. Run only the preview first, verify every matching institution and account, then run the delete block. It targets only `TEST-*` institutions, the `EduTrack Test Institution` name, and `edutrack-*` addresses under `example.com`.

## Phase 3 migrations

Do not blindly apply migrations to an existing project. Direct RLS changes were made outside migration history. First inspect the live schema and migration history over a trusted connection, review a backup, and prepare and test a reconciliation plan in an isolated environment.

The migrations create institution-scoped academic records, auth-user synchronization, role helpers, assignment and registration policies, and administrator or lecturer write boundaries.

Live deployment and independent RLS tests require a linked Supabase project and were not run in this environment.

## Phase 5 result workflow

The Phase 5 migration defines result snapshots, review history, publications, corrections, audit hashing, and privileged transition RPCs. System administrators inherit Examination Officer permissions for review and publication. The examination_officer role is not used by the application. Follow-up migrations lock scores outside draft status, calculate weighted percentages and configured letter grades for approved snapshots, and reject empty, incomplete, or ungraded publication snapshots. Do not apply migrations to an existing project until migration history is reconciled, then verify the RPC behavior and RLS policies server-side with an isolated test database before publication.

## Phase 6 student portal

The student portal migration adds appeals, appeal attachments, official/unofficial transcripts, and transcript-verification records. Student published-result access remains governed by `is_published = true` plus the student's own `user_id` record.

Appeals use a server RPC and may not directly modify academic results. Transcript verification must be implemented through a server-side RPC that returns only authenticity status and minimum transcript metadata.

## Phase 7 administration

The Phase 7 migration adds configurable at-risk rules, at-risk evidence flags, degree requirements, saved views, generated-report records, and institution metric views.

At-risk generation is transparent and evidence-based. GPA-decline and low-assessment indicators require additional historical aggregations before activation. Report records are queued for server processing; no PDF or spreadsheet is claimed to exist until a worker writes and verifies the output.

## Phase 8 mobile

The Phase 8 migration adds in-app notifications, notification preferences, active sessions, feature flags, and hashed push tokens. Notification read and session revocation operations use server RPCs; direct authenticated writes are revoked.

The app includes connectivity monitoring, Drift local cache, biometric unlock, Android and iOS deep-link schemes, and notification-center/settings screens. Push delivery is not claimed operational until FCM/APNS provider credentials, platform configuration, and delivery workers are configured and tested.

## Phase 9 deployment gate

Before a production release:

1. Create and link the Supabase project.
2. Reconcile migration history and test reviewed migrations in an isolated environment before deployment.
3. Run RLS tests for every role and institution scope.
4. Configure Edge Functions and HMAC secrets outside Flutter.
5. Configure FCM/APNS credentials and push delivery workers.
6. Configure PDF, Excel, transcript, and report generation workers.
7. Verify Android, iOS, web, signing, and store requirements.
8. Run the full test suite against the deployed database.

Before publication:

- A result submission must progress through approved status
- An Examination Officer must perform review and publication RPC operations
- Rejection requires a non-empty reason
- Publication creates snapshots and audit records server-side
- Published corrections require a reason and separate approval workflow

Do not place the Supabase service-role key in Flutter source, release artifacts, environment files used by the app, or any public configuration.
