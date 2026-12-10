import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/academic_entities.dart';
import 'academic_providers.dart';

class AcademicManagementScreen extends ConsumerWidget {
  const AcademicManagementScreen({super.key});

  Future<void> _showCreateCourse(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final titleController = TextEditingController();
    final creditController = TextEditingController(text: '3');
    String? departmentId;
    String? programmeId;

    final departments = await ref.read(departmentsProvider.future);
    if (!context.mounted) return;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create course'),
          content: Form(
            key: formKey,
            child: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Department'),
                      items: departments
                          .map((department) => DropdownMenuItem<String>(
                                value: department.id,
                                child: Text('${department.code} - ${department.name}'),
                              ))
                          .toList(),
                      onChanged: (value) => departmentId = value,
                      validator: (value) => value == null ? 'Select a department.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: codeController,
                      decoration: const InputDecoration(labelText: 'Course code'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Enter a course code.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Course title'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? 'Enter a course title.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: creditController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Credit units'),
                      validator: (value) {
                        final parsed = double.tryParse(value ?? '');
                        return parsed == null || parsed <= 0
                            ? 'Enter a positive credit value.'
                            : null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  await ref.read(academicRepositoryProvider).createCourse(
                        departmentId: departmentId!,
                        programmeId: programmeId,
                        code: codeController.text,
                        title: titleController.text,
                        creditUnits: double.parse(creditController.text),
                      );
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop(true);
                  }
                } catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(content: Text('Unable to create course. Check permissions and values.')),
                    );
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    codeController.dispose();
    titleController.dispose();
    creditController.dispose();

    if (created == true) {
      ref.invalidate(coursesProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Management'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(coursesProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCourse(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Create course'),
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 12),
                Text('Unable to load courses', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                  'Verify the account has an institution and administrator permission.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No courses are configured for this institution.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final CourseSummary course = items[index];
              return Card(
                child: ListTile(
                  title: Text('${course.code} - ${course.title}'),
                  subtitle: Text('${course.creditUnits.toStringAsFixed(1)} credit units'),
                  trailing: Chip(label: Text(course.status)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
