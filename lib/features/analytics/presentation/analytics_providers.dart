import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/analytics_repository.dart';
import '../domain/analytics_entities.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository(Supabase.instance.client);
});

final institutionalMetricsProvider = FutureProvider<InstitutionalMetrics>((ref) {
  return ref.watch(analyticsRepositoryProvider).getMetrics();
});
