# EduTrack

EduTrack is a mobile-first digital examination and results management application built with Flutter and Supabase.

The current foundation provides the application shell, theme, routing, Supabase bootstrap, configuration validation, and email/password authentication entry point.

## Prerequisites

- Dart 3.13.7 or compatible
- Flutter stable
- A Supabase project

## Supabase configuration

Create a Supabase project and run the app with public client configuration only:

```powershell
flutter run --dart-define=SUPABASE_URL=https://hffucmxhvnpbconbyjtt.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_P-dFfIf-lNDwPpXM63-0Zg_hQm9RnH1
```

Use the publishable/anon key intended for client applications. Never place a service-role key in this project or in release configuration.

If configuration is missing, the login screen identifies the required environment values.

## Development

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Architecture

Phase 2 establishes:

- Feature-first source folders
- Riverpod dependencies
- GoRouter navigation
- Light, dark, and system themes
- Supabase authentication bootstrap
- Secure environment configuration
- Login and authenticated shell states

The role-aware dashboard is organized under `lib/features/dashboard/`:

- `domain/` contains role, navigation, and repository contracts.
- `data/` reads active role assignments and academic records from Supabase.
- `presentation/` contains Riverpod providers and responsive role-specific screens.

Administrators, examination officers, lecturers, and students see different navigation. Accounts with multiple active roles can switch workspaces. Supabase RLS remains responsible for authorization.

## Deployment status

- Static analysis passes
- Complete Flutter test suite passes
- Web build artifacts are available in `build/web`
- Android debug APK is available in `build/app/outputs/flutter-apk/app-debug.apk`
- iOS archive requires macOS and Apple signing credentials
- Windows desktop build requires the Visual Studio C++ workload
- The connected project has academic structure tables, but results, submissions, and notifications tables are not yet available through its Data API. Their screens show an unavailable state.
- Push notifications require FCM/APNS configuration and delivery workers

## Supabase migrations

Review and test migrations in a separate environment before deploying them. Some RLS changes were applied directly to the connected database, so reconcile its migration history before using `supabase db push`; an unreviewed push may conflict with existing objects. A typical linked-project workflow begins with:

```powershell
supabase login
supabase link --project-ref your-project-ref
supabase db push
```
