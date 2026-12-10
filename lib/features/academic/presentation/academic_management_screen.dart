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

  Future<void> _showCreateFaculty(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create faculty'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: codeController, decoration: const InputDecoration(labelText: 'Faculty code'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a faculty code.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Faculty name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a faculty name.' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).createFaculty(code: codeController.text, name: nameController.text);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Create')),
        ],
      ),
    );

    codeController.dispose();
    nameController.dispose();
    if (created == true) ref.invalidate(facultiesProvider);
  }

  Future<void> _showCreateDepartment(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    String? facultyId;
    final faculties = await ref.read(facultiesProvider.future);
    if (!context.mounted) return;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create department'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Faculty'), items: faculties.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => facultyId = value, validator: (value) => value == null ? 'Select a faculty.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: codeController, decoration: const InputDecoration(labelText: 'Department code'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a department code.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Department name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a department name.' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).createDepartment(facultyId: facultyId!, code: codeController.text, name: nameController.text);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Create')),
        ],
      ),
    );

    codeController.dispose();
    nameController.dispose();
    if (created == true) ref.invalidate(departmentsProvider);
  }

  Future<void> _showRegisterStudent(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final studentId = TextEditingController();
    final firstName = TextEditingController();
    final lastName = TextEditingController();
    final email = TextEditingController();
    final admissionYear = TextEditingController(text: DateTime.now().year.toString());
    String? departmentId;
    String? programmeId;
    final departments = await ref.read(departmentsProvider.future);
    final programmes = await ref.read(programmesProvider.future);
    if (!context.mounted) return;

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register student'),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: studentId, decoration: const InputDecoration(labelText: 'Student ID'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a student ID.' : null),
                  TextFormField(controller: firstName, decoration: const InputDecoration(labelText: 'First name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a first name.' : null),
                  TextFormField(controller: lastName, decoration: const InputDecoration(labelText: 'Last name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a last name.' : null),
                  TextFormField(controller: email, decoration: const InputDecoration(labelText: 'Email (optional)'), keyboardType: TextInputType.emailAddress),
                  DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Department'), items: departments.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => departmentId = value, validator: (value) => value == null ? 'Select a department.' : null),
                  DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Programme'), items: programmes.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => programmeId = value, validator: (value) => value == null ? 'Select a programme.' : null),
                  TextFormField(controller: admissionYear, decoration: const InputDecoration(labelText: 'Admission year'), keyboardType: TextInputType.number, validator: (value) => int.tryParse(value ?? '') == null ? 'Enter a valid year.' : null),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).registerStudent(studentId: studentId.text, firstName: firstName.text, lastName: lastName.text, departmentId: departmentId!, programmeId: programmeId!, admissionYear: int.parse(admissionYear.text), email: email.text);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Register')),
        ],
      ),
    );

    for (final controller in [studentId, firstName, lastName, email, admissionYear]) {
      controller.dispose();
    }
  }

  Future<void> _showRegisterLecturer(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final staffId = TextEditingController();
    final firstName = TextEditingController();
    final lastName = TextEditingController();
    final email = TextEditingController();
    String? departmentId;
    final departments = await ref.read(departmentsProvider.future);

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register lecturer'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: staffId, decoration: const InputDecoration(labelText: 'Staff ID'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a staff ID.' : null),
              TextFormField(controller: firstName, decoration: const InputDecoration(labelText: 'First name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a first name.' : null),
              TextFormField(controller: lastName, decoration: const InputDecoration(labelText: 'Last name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a last name.' : null),
              TextFormField(controller: email, decoration: const InputDecoration(labelText: 'Email (optional)'), keyboardType: TextInputType.emailAddress),
              DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Department'), items: departments.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => departmentId = value, validator: (value) => value == null ? 'Select a department.' : null),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).registerLecturer(staffId: staffId.text, firstName: firstName.text, lastName: lastName.text, departmentId: departmentId!, email: email.text);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Register')),
        ],
      ),
    );

    for (final controller in [staffId, firstName, lastName, email]) {
      controller.dispose();
    }
  }

  Future<void> _showCreateProgramme(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    String? departmentId;
    final departments = await ref.read(departmentsProvider.future);

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create programme'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Department'), items: departments.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => departmentId = value, validator: (value) => value == null ? 'Select a department.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: codeController, decoration: const InputDecoration(labelText: 'Programme code'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a programme code.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Programme name'), validator: (value) => value?.trim().isEmpty == true ? 'Enter a programme name.' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).createProgramme(departmentId: departmentId!, code: codeController.text, name: nameController.text);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Create')),
        ],
      ),
    );

    codeController.dispose();
    nameController.dispose();
    ref.invalidate(programmesProvider);
  }

  Future<void> _showAssignLecturer(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    String? lecturerId;
    String? courseId;
    String? sessionId;
    String? semesterId;
    final lecturers = await ref.read(lecturersProvider.future);
    final courses = await ref.read(coursesProvider.future);
    final sessions = await ref.read(sessionsProvider.future);
    final semesters = await ref.read(semestersProvider.future);

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Assign lecturer to course'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Lecturer'), items: lecturers.map((item) => DropdownMenuItem(value: item.id, child: Text('${item.staffId} - ${item.name}'))).toList(), onChanged: (value) => lecturerId = value, validator: (value) => value == null ? 'Select a lecturer.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Course'), items: courses.map((item) => DropdownMenuItem(value: item.id, child: Text('${item.code} - ${item.title}'))).toList(), onChanged: (value) => courseId = value, validator: (value) => value == null ? 'Select a course.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Academic session'), items: sessions.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => sessionId = value, validator: (value) => value == null ? 'Select a session.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Semester'), items: semesters.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => semesterId = value, validator: (value) => value == null ? 'Select a semester.' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).assignLecturerCourse(lecturerId: lecturerId!, courseId: courseId!, sessionId: sessionId!, semesterId: semesterId!);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Assign')),
        ],
      ),
    );
  }

  Future<void> _showRegisterStudentCourse(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    String? studentId;
    String? courseId;
    String? sessionId;
    String? semesterId;
    final students = await ref.read(studentsProvider.future);
    final courses = await ref.read(coursesProvider.future);
    final sessions = await ref.read(sessionsProvider.future);
    final semesters = await ref.read(semestersProvider.future);

    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register student for course'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Student'), items: students.map((item) => DropdownMenuItem(value: item.id, child: Text('${item.studentId} - ${item.name}'))).toList(), onChanged: (value) => studentId = value, validator: (value) => value == null ? 'Select a student.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Course'), items: courses.map((item) => DropdownMenuItem(value: item.id, child: Text('${item.code} - ${item.title}'))).toList(), onChanged: (value) => courseId = value, validator: (value) => value == null ? 'Select a course.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Academic session'), items: sessions.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => sessionId = value, validator: (value) => value == null ? 'Select a session.' : null),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: 'Semester'), items: semesters.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(), onChanged: (value) => semesterId = value, validator: (value) => value == null ? 'Select a semester.' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(academicRepositoryProvider).registerStudentCourse(studentId: studentId!, courseId: courseId!, sessionId: sessionId!, semesterId: semesterId!);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop(true);
          }, child: const Text('Register')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Management'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Add academic records',
            onSelected: (value) {
              switch (value) {
                case 'faculty':
                  _showCreateFaculty(context, ref);
                case 'department':
                  _showCreateDepartment(context, ref);
                case 'programme':
                  _showCreateProgramme(context, ref);
                case 'student':
                  _showRegisterStudent(context, ref);
                case 'lecturer':
                  _showRegisterLecturer(context, ref);
                case 'assign_lecturer':
                  _showAssignLecturer(context, ref);
                case 'register_course':
                  _showRegisterStudentCourse(context, ref);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'faculty', child: Text('Create faculty')),
              PopupMenuItem(value: 'department', child: Text('Create department')),
              PopupMenuItem(value: 'programme', child: Text('Create programme')),
              PopupMenuItem(value: 'student', child: Text('Register student')),
              PopupMenuItem(value: 'lecturer', child: Text('Register lecturer')),
              PopupMenuItem(value: 'assign_lecturer', child: Text('Assign lecturer to course')),
              PopupMenuItem(value: 'register_course', child: Text('Register student for course')),
            ],
          ),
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
