import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_environment.dart';

Future<void> bootstrap() async {
  if (!AppEnvironment.isConfigured) {
    return;
  }

  await Supabase.initialize(
    url: AppEnvironment.supabaseUrl,
    publishableKey: AppEnvironment.supabasePublishableKey,
    authOptions: FlutterAuthClientOptions(
      detectSessionInUriPredicate: (uri) =>
          uri.scheme == 'edutrack' &&
          uri.host == 'reset-password-callback',
    ),
  );
}
