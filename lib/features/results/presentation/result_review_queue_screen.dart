import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/result_workflow.dart';
import 'result_workflow_providers.dart';

class ResultReviewQueueScreen extends ConsumerWidget {
  const ResultReviewQueueScreen({super.key});

  Future<void> _reject(BuildContext context, WidgetRef ref, String submissionId) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject result submission'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Mandatory rejection reason',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    final reason = controller.text.trim();
    controller.dispose();
    if (confirmed != true || reason.isEmpty) return;

    await ref.read(resultWorkflowRepositoryProvider).transition(
          submissionId: submissionId,
          status: 'rejected',
          reason: reason,
        );
    ref.invalidate(resultQueueProvider);
  }

  Future<void> _publish(BuildContext context, WidgetRef ref, String submissionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Publish approved results'),
        content: const Text('Students will immediately see these published results.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final count = await ref.read(resultWorkflowRepositoryProvider).publish(submissionId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count student result(s) published.')),
      );
    }
    ref.invalidate(resultQueueProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(resultQueueProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result Review Queue'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(resultQueueProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Unable to load result submissions.'),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No submissions require review.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final status = ResultWorkflow.parse(item.status);
              final canApprove = status == ResultSubmissionStatus.underReview;
              final canReject = status == ResultSubmissionStatus.submitted ||
                  status == ResultSubmissionStatus.underReview;
              final canPublish = status == ResultSubmissionStatus.approved;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.status, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('Submission: ${item.id}'),
                      Text('Course: ${item.courseId}'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (status == ResultSubmissionStatus.submitted)
                            FilledButton.tonal(
                              onPressed: () async {
                                await ref.read(resultWorkflowRepositoryProvider).transition(
                                      submissionId: item.id,
                                      status: 'under_review',
                                    );
                                ref.invalidate(resultQueueProvider);
                              },
                              child: const Text('Begin review'),
                            ),
                          if (canApprove)
                            FilledButton(
                              onPressed: () async {
                                await ref.read(resultWorkflowRepositoryProvider).transition(
                                      submissionId: item.id,
                                      status: 'approved',
                                    );
                                ref.invalidate(resultQueueProvider);
                              },
                              child: const Text('Approve'),
                            ),
                          if (canReject)
                            OutlinedButton(
                              onPressed: () => _reject(context, ref, item.id),
                              child: const Text('Reject'),
                            ),
                          if (canPublish)
                            FilledButton.icon(
                              onPressed: () => _publish(context, ref, item.id),
                              icon: const Icon(Icons.publish_outlined),
                              label: const Text('Publish'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
