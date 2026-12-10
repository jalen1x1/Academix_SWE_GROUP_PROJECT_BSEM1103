import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'student_portal_providers.dart';

class PublishedResultsScreen extends ConsumerWidget {
  const PublishedResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(publishedResultsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Published Results')),
      body: results.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Unable to load published results.'),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No published results are available.'));
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(publishedResultsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                final grade = item.letterGrade ?? 'Pending';
                final point = item.gradePoint?.toStringAsFixed(2) ?? '--';

                return Card(
                  child: ListTile(
                    title: Text('${item.courseCode} - ${item.courseTitle}'),
                    subtitle: Text('${item.semesterName} - ${item.sessionName}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(grade, style: Theme.of(context).textTheme.titleMedium),
                        Text(point),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
