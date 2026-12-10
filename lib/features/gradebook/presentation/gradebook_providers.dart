import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_gradebook_repository.dart';
import '../domain/gradebook_repository.dart';

final gradebookRepositoryProvider = Provider<GradebookRepository>((ref) {
  return SupabaseGradebookRepository(Supabase.instance.client);
});
