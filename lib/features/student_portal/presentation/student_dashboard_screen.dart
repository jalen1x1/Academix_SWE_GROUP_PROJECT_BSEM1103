import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'student_portal_providers.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(studentProfileProvider);
    final results = ref.watch(publishedResultsProvider);

    var includedCredits = 0.0;
    var qualityPoints = 0.0;
    results.whenData((items) {
      for (final item in items) {
        if (item.gradePoint == null) continue;
        includedCredits += item.creditUnits;
        qualityPoints += item.creditUnits * item.gradePoint!;
      }
    });

    final cgpa = includedCredits == 0 ? 0.0 : qualityPoints / includedCredits;

    return Scaffold(
      appBar: AppBar(title: const Text('Student Dashboard')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(studentProfileProvider);
          ref.invalidate(publishedResultsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            profile.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Unable to load profile.'),
              data: (student) => Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                  title: Text(student.fullName),
                  subtitle: Text('${student.studentId} - ${student.status}'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Cumulative GPA'),
                    Text(
                      cgpa.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            results.when(
              loading: () => const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (_, _) => const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Unable to load published results.'),
                ),
              ),
              data: (items) => Card(
                child: ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: const Text('Published results'),
                  subtitle: Text('${items.length} course result(s)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/student/results'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
