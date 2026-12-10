import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../analytics/presentation/analytics_providers.dart';

class ReportQueueScreen extends ConsumerWidget {
  const ReportQueueScreen({super.key});

  Future<void> _queueReport(BuildContext context, WidgetRef ref) async {
    final formatController = ValueNotifier<String>('pdf');

    final format = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Generate report'),
        content: ValueListenableBuilder<String>(
          valueListenable: formatController,
          builder: (context, value, _) => DropdownButtonFormField<String>(
            initialValue: value,
            decoration: const InputDecoration(labelText: 'Output format'),
            items: const [
              DropdownMenuItem(value: 'pdf', child: Text('PDF')),
              DropdownMenuItem(value: 'csv', child: Text('CSV')),
              DropdownMenuItem(value: 'xlsx', child: Text('Excel')),
            ],
            onChanged: (newValue) {
              if (newValue != null) formatController.value = newValue;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, formatController.value),
            child: const Text('Queue'),
          ),
        ],
      ),
    );

    formatController.dispose();
    if (format == null) return;

    await ref.read(analyticsRepositoryProvider).generateReport(
          reportType: 'institutional_performance',
          outputFormat: format,
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report queued for server generation.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _queueReport(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Queue report'),
      ),
      body: const Center(
        child: Text('Report status is available after the generation worker is configured.'),
      ),
    );
  }
}
