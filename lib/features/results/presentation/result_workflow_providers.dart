import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/result_workflow_repository.dart';

final resultWorkflowRepositoryProvider = Provider<ResultWorkflowRepository>((ref) {
  return ResultWorkflowRepository(Supabase.instance.client);
});

final resultQueueProvider = FutureProvider<List<ResultSubmissionSummary>>((ref) {
  return ref.watch(resultWorkflowRepositoryProvider).listQueue();
});
