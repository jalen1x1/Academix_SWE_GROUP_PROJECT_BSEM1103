# Academix

Academix is an in-development Flutter and Supabase application for academic records and results management. It is not yet ready for production use.

## Current functionality and limitations

- Email/password sign-in, persistent Supabase sessions, sign-out, and role-aware dashboards for administrators, examination officers, lecturers, and students.
- Institution-scoped academic records, assigned courses, gradebook, results review, student portal, analytics, notification, and report queue screens have implementation foundations. Their availability depends on the deployed database and permissions.
- Grading boundaries and assessment weights are modeled as configuration; institutions must supply and verify their own regulations. DNA and DNS are currently excluded from the local GPA calculation pending institutional policy.
- The checked-in result snapshot function currently creates results without calculated marks or grades. Score locking and the complete submission-to-publication workflow require server-side repair and independent permission testing. **Do not use the existing workflow to publish official results.**
- Report generation is queued for a server worker; PDF, Excel, and transcript generation and delivery are not implemented end to end. Push delivery requires platform configuration and workers. Registration, password recovery, account management, and several administrative workflows remain incomplete.

## Stack and architecture

Flutter and Dart provide the UI, Riverpod manages state, GoRouter handles navigation, and Supabase provides authentication and PostgreSQL. Feature code is under `lib/features`, shared routing and configuration under `lib/core`, and database migrations under `supabase/migrations`. UI route guards supplement, but do not replace, database authorization.

## Setup and run

Install Flutter with Dart 3.13.7 or a compatible SDK and obtain the Supabase project's **public** URL and publishable key. Never bundle a service-role or secret key into Flutter.

```powershell
flutter pub get
flutter run --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Replace the placeholders with public client values. VS Code launch profiles can also supply Dart defines. App identifiers, the existing deep-link scheme, and local cache names retain their previous values for compatibility.

## Database and security

The connected project is partially provisioned. Some RLS changes were applied directly and have not been reconciled with migration history. Inspect the live schema, grants, policies, functions, and migration history over a trusted connection and review a backup before preparing any deployment. Do not reset the database or run the untracked migration runner or an unreviewed `supabase db push`. A Data API 404 may mean a missing table or a table not exposed through grants.

Before release, verify all role and institution boundaries, prevent edits to approved or published results, implement auditable corrections, configure authoritative grading rules, and test the complete workflow against an isolated environment. Rotate any credentials previously disclosed in chat and keep server secrets outside the repository and client build.

## Testing and builds

```powershell
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --debug --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
flutter build web --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Platform release builds additionally require the appropriate SDK, signing and deployment configuration. iOS and macOS builds require macOS; Windows desktop builds require Visual Studio C++ tooling. Passing local tests does not establish backend security or production readiness.
