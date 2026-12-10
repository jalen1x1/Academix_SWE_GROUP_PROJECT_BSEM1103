import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../results/presentation/result_workflow_providers.dart';
import '../../student_portal/presentation/student_portal_providers.dart';
import '../domain/dashboard_data.dart';
import '../domain/dashboard_role.dart';
import 'dashboard_providers.dart';

const _accent = Color(0xFF5548DE);
const _ink = Color(0xFF192234);
const _muted = Color(0xFF687385);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DashboardRole? _selectedRole;
  DashboardSection _section = DashboardSection.home;
  String _search = '';

  Future<void> _signOut() async {
    try {
      await ref.read(dashboardRepositoryProvider).signOut();
      ref.invalidate(dashboardIdentityProvider);
      if (mounted) context.go('/login');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to sign out. Please try again.'),
          ),
        );
      }
    }
  }

  void _selectSection(DashboardSection section) {
    setState(() {
      _section = section;
      _search = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(dashboardIdentityProvider)
        .when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.account_circle_outlined,
                      size: 40,
                      color: _muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Unable to load your account',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Check your connection or contact your administrator.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () =>
                          ref.invalidate(dashboardIdentityProvider),
                      child: const Text('Try again'),
                    ),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (account) {
            final role = account.roles.contains(_selectedRole)
                ? _selectedRole!
                : account.roles.first;
            final sections = role.sections;
            final selected = sections.contains(_section)
                ? _section
                : DashboardSection.home;
            final wide = MediaQuery.sizeOf(context).width >= 700;
            return Scaffold(
              backgroundColor: const Color(0xFFF6F7FB),
              appBar: _header(account, role),
              body: SafeArea(
                child: Row(
                  children: [
                    if (wide) ...[
                      NavigationRail(
                        backgroundColor: Colors.white,
                        selectedIndex: sections.indexOf(selected),
                        onDestinationSelected: (index) =>
                            _selectSection(sections[index]),
                        labelType: NavigationRailLabelType.all,
                        indicatorColor: const Color(0xFFEDEBFF),
                        selectedIconTheme: const IconThemeData(color: _accent),
                        destinations: sections
                            .map(
                              (section) => NavigationRailDestination(
                                icon: Icon(_sectionIcon(section)),
                                label: Text(_sectionLabel(section)),
                              ),
                            )
                            .toList(),
                      ),
                      const VerticalDivider(width: 1),
                    ],
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: _content(account, role, selected),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: wide
                  ? null
                  : NavigationBar(
                      backgroundColor: Colors.white,
                      indicatorColor: const Color(0xFFEDEBFF),
                      selectedIndex: sections.indexOf(selected),
                      onDestinationSelected: (index) =>
                          _selectSection(sections[index]),
                      destinations: sections
                          .map(
                            (section) => NavigationDestination(
                              icon: Icon(_sectionIcon(section)),
                              selectedIcon: Icon(
                                _sectionIcon(section),
                                color: _accent,
                              ),
                              label: _sectionLabel(section),
                            ),
                          )
                          .toList(),
                    ),
            );
          },
        );
  }

  PreferredSizeWidget _header(DashboardIdentity account, DashboardRole role) =>
      AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Academix',
              style: TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
        actions: [
          if (account.roles.length > 1)
            PopupMenuButton<DashboardRole>(
              tooltip: 'Switch role',
              icon: const Icon(Icons.swap_horiz_rounded),
              initialValue: role,
              itemBuilder: (context) => account.roles
                  .map(
                    (item) =>
                        PopupMenuItem(value: item, child: Text(item.label)),
                  )
                  .toList(),
              onSelected: (value) => setState(() {
                _selectedRole = value;
                _section = DashboardSection.home;
              }),
            ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => _selectSection(DashboardSection.profile),
            icon: const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFEDEBFF),
              child: Icon(Icons.person_outline, color: _accent, size: 20),
            ),
          ),
          const SizedBox(width: 12),
        ],
      );

  Widget _content(
    DashboardIdentity account,
    DashboardRole role,
    DashboardSection section,
  ) => switch (section) {
    DashboardSection.home => _overview(account, role),
    DashboardSection.courses => _courses(account, role),
    DashboardSection.students => _students(account),
    DashboardSection.review => _review(),
    DashboardSection.results => _results(role),
    DashboardSection.profile => _profile(account, role),
  };

  Widget _overview(DashboardIdentity account, DashboardRole role) {
    final courses = ref.watch(dashboardCoursesProvider((account, role)));
    final showStudents = role == DashboardRole.administrator;
    final students = showStudents
        ? ref.watch(dashboardStudentsProvider(account))
        : null;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dashboardCoursesProvider((account, role)));
        if (showStudents) ref.invalidate(dashboardStudentsProvider(account));
        if (role == DashboardRole.student) {
          ref.invalidate(publishedResultsProvider);
        }
        if (role == DashboardRole.administrator) {
          ref.invalidate(resultQueueProvider);
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 32),
        children: [
          Text(
            DateFormat('EEEE, MMMM d').format(DateTime.now()).toUpperCase(),
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Welcome, ${account.displayName}',
            style: const TextStyle(
              color: _ink,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${role.label}  |  ${account.institutionName}',
            style: const TextStyle(color: _muted, fontSize: 14),
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF252349),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF494376),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    color: Color(0xFFE2DFFF),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _roleHeading(role),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        account.institutionName,
                        style: const TextStyle(
                          color: Color(0xFFD4D2E6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _SectionHeading(title: 'At a glance'),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < 480
                  ? (constraints.maxWidth - 10) / 2
                  : (constraints.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: width,
                    child: _Metric(
                      label: role == DashboardRole.lecturer
                          ? 'Assigned courses'
                          : role == DashboardRole.student
                          ? 'Registered courses'
                          : 'Courses',
                      icon: Icons.menu_book_outlined,
                      value: courses.when(
                        data: (items) => '${items.length}',
                        loading: () => '...',
                        error: (_, _) => '--',
                      ),
                      color: _accent,
                    ),
                  ),
                  if (showStudents)
                    SizedBox(
                      width: width,
                      child: _Metric(
                        label: 'Students',
                        icon: Icons.people_outline_rounded,
                        value: students!.when(
                          data: (items) => '${items.length}',
                          loading: () => '...',
                          error: (_, _) => '--',
                        ),
                        color: const Color(0xFF16877F),
                      ),
                    ),
                  if (role == DashboardRole.student)
                    SizedBox(
                      width: width,
                      child: _Metric(
                        label: 'Published results',
                        icon: Icons.fact_check_outlined,
                        value: ref
                            .watch(publishedResultsProvider)
                            .when(
                              data: (items) => '${items.length}',
                              loading: () => '...',
                              error: (_, _) => '--',
                            ),
                        color: const Color(0xFF16877F),
                      ),
                    ),
                  if (role == DashboardRole.administrator)
                    SizedBox(
                      width: width,
                      child: _Metric(
                        label: 'Review queue',
                        icon: Icons.assignment_turned_in_outlined,
                        value: ref
                            .watch(resultQueueProvider)
                            .when(
                              data: (items) => '${items.length}',
                              loading: () => '...',
                              error: (_, _) => '--',
                            ),
                        color: const Color(0xFFD48334),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 28),
          _SectionHeading(
            title: role == DashboardRole.student
                ? 'Your courses'
                : role == DashboardRole.lecturer
                ? 'Assigned courses'
                : 'Course directory',
            action: role.sections.contains(DashboardSection.courses)
                ? () => _selectSection(DashboardSection.courses)
                : null,
          ),
          const SizedBox(height: 12),
          courses.when(
            loading: () => const _StateMessage(
              message: 'Loading courses...',
              loading: true,
            ),
            error: (_, _) => _StateMessage(
              message: 'Courses could not be loaded.',
              onRetry: () =>
                  ref.invalidate(dashboardCoursesProvider((account, role))),
            ),
            data: (items) => items.isEmpty
                ? const _StateMessage(message: 'No courses available yet.')
                : Column(
                    children: items
                        .take(3)
                        .map((course) => _CourseRow(course: course))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _courses(DashboardIdentity account, DashboardRole role) {
    final courses = ref.watch(dashboardCoursesProvider((account, role)));
    return _page(
      title: role == DashboardRole.lecturer
          ? 'Assigned courses'
          : role == DashboardRole.student
          ? 'My courses'
          : 'Courses',
      subtitle: account.institutionName,
      action: role == DashboardRole.administrator
          ? TextButton.icon(
              onPressed: () => context.push('/academic'),
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Manage'),
            )
          : null,
      child: courses.when(
        loading: () =>
            const _StateMessage(message: 'Loading courses...', loading: true),
        error: (_, _) => _StateMessage(
          message: 'Courses could not be loaded.',
          onRetry: () =>
              ref.invalidate(dashboardCoursesProvider((account, role))),
        ),
        data: (items) => items.isEmpty
            ? const _StateMessage(message: 'No courses available yet.')
            : Column(
                children: items
                    .map(
                      (course) => _CourseRow(
                        course: course,
                        onTap:
                            role == DashboardRole.lecturer &&
                                course.courseId != null &&
                                course.sessionId != null &&
                                course.semesterId != null
                            ? () => context.push(
                                '/gradebook/${course.courseId}/${course.sessionId}/${course.semesterId}',
                              )
                            : null,
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }

  Widget _students(DashboardIdentity account) {
    final students = ref.watch(dashboardStudentsProvider(account));
    return _page(
      title: 'Students',
      subtitle: account.institutionName,
      action: PopupMenuButton<String>(
        tooltip: 'Add academic record',
        onSelected: (value) => context.push('/academic?action=$value'),
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'student',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person_add_alt_1),
              title: Text('Add student'),
            ),
          ),
          PopupMenuItem(
            value: 'lecturer',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.school_outlined),
              title: Text('Add lecturer'),
            ),
          ),
          PopupMenuItem(
            value: 'faculty',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.account_balance_outlined),
              title: Text('Add faculty'),
            ),
          ),
          PopupMenuItem(
            value: 'department',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.domain_outlined),
              title: Text('Add department'),
            ),
          ),
          PopupMenuItem(
            value: 'programme',
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.school),
              title: Text('Add programme'),
            ),
          ),
        ],
        child: FilledButton.icon(
          onPressed: null,
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
      ),
      child: students.when(
        loading: () =>
            const _StateMessage(message: 'Loading students...', loading: true),
        error: (_, _) => _StateMessage(
          message: 'Students could not be loaded.',
          onRetry: () => ref.invalidate(dashboardStudentsProvider(account)),
        ),
        data: (items) {
          final matches = items
              .where(
                (student) => '${student.name} ${student.studentId}'
                    .toLowerCase()
                    .contains(_search.toLowerCase()),
              )
              .toList();
          return Column(
            children: [
              TextField(
                onChanged: (value) => setState(() => _search = value.trim()),
                decoration: const InputDecoration(
                  hintText: 'Search name or student ID',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              if (matches.isEmpty)
                _StateMessage(
                  message: items.isEmpty
                      ? 'No students available yet.'
                      : 'No matching students.',
                )
              else
                ...matches.map(
                  (student) => _RecordRow(
                    icon: Icons.person_outline,
                    title: student.name,
                    subtitle: student.studentId,
                    trailing: student.status,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _review() => _page(
    title: 'Review queue',
    subtitle: 'Result submissions',
    child: ref
        .watch(resultQueueProvider)
        .when(
          loading: () => const _StateMessage(
            message: 'Loading submissions...',
            loading: true,
          ),
          error: (_, _) => _StateMessage(
            message: 'The review queue is unavailable.',
            onRetry: () => ref.invalidate(resultQueueProvider),
          ),
          data: (items) => items.isEmpty
              ? const _StateMessage(
                  message: 'No submissions are awaiting review.',
                )
              : Column(
                  children: [
                    ...items.map(
                      (item) => _RecordRow(
                        icon: Icons.description_outlined,
                        title: 'Submission ${item.id}',
                        subtitle: 'Course ${item.courseId}',
                        trailing: item.status.replaceAll('_', ' '),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => context.push('/results/review'),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Open review queue'),
                    ),
                  ],
                ),
        ),
  );

  Widget _results(DashboardRole role) => _page(
    title: 'Results',
    subtitle: 'Published course results',
    child: ref
        .watch(role == DashboardRole.administrator
            ? institutionPublishedResultsProvider
            : publishedResultsProvider)
        .when(
          loading: () =>
              const _StateMessage(message: 'Loading results...', loading: true),
          error: (_, _) => _StateMessage(
            message: 'Published results are unavailable.',
            onRetry: () => role == DashboardRole.administrator
                ? ref.invalidate(institutionPublishedResultsProvider)
                : ref.invalidate(publishedResultsProvider),
          ),
          data: (items) => items.isEmpty
              ? const _StateMessage(message: 'No published results yet.')
              : Column(
                  children: items
                      .map(
                        (item) => _RecordRow(
                          icon: Icons.fact_check_outlined,
                          title: '${item.courseCode}  ${item.courseTitle}',
                          subtitle:
                              '${item.sessionName}  |  ${item.semesterName}',
                          trailing: item.letterGrade ?? 'Incomplete',
                        ),
                      )
                      .toList(),
                ),
        ),
  );

  Widget _profile(DashboardIdentity account, DashboardRole role) => _page(
    title: 'Profile',
    subtitle: account.institutionName,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecordRow(
          icon: Icons.person_outline,
          title: account.displayName,
          subtitle: role.label,
        ),
        _RecordRow(
          icon: Icons.alternate_email,
          title: 'Email',
          subtitle: account.email,
        ),
        _RecordRow(
          icon: Icons.business_outlined,
          title: 'Institution',
          subtitle: account.institutionName,
        ),
        const SizedBox(height: 20),
        FilledButton.tonalIcon(
          onPressed: () => context.push('/change-password'),
          icon: const Icon(Icons.lock_reset),
          label: const Text('Change password'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _signOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    ),
  );

  Widget _page({
    required String title,
    required String subtitle,
    required Widget child,
    Widget? action,
  }) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(color: _muted)),
              ],
            ),
          ),
          ?action,
        ],
      ),
      const SizedBox(height: 24),
      child,
    ],
  );
}

String _roleHeading(DashboardRole role) => switch (role) {
  DashboardRole.administrator => 'Institution overview',
  DashboardRole.lecturer => 'Teaching workspace',
  DashboardRole.student => 'Your academic journey',
};

String _sectionLabel(DashboardSection section) => switch (section) {
  DashboardSection.home => 'Home',
  DashboardSection.courses => 'Courses',
  DashboardSection.students => 'Students',
  DashboardSection.review => 'Review',
  DashboardSection.results => 'Results',
  DashboardSection.profile => 'Profile',
};

IconData _sectionIcon(DashboardSection section) => switch (section) {
  DashboardSection.home => Icons.dashboard_outlined,
  DashboardSection.courses => Icons.menu_book_outlined,
  DashboardSection.students => Icons.people_outline_rounded,
  DashboardSection.review => Icons.fact_check_outlined,
  DashboardSection.results => Icons.bar_chart_rounded,
  DashboardSection.profile => Icons.person_outline_rounded,
};

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action});
  final String title;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (action != null)
        TextButton(onPressed: action, child: const Text('View all')),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 116),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFE8EAF0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: color),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            color: _ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
      ],
    ),
  );
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, this.onTap});
  final DashboardCourse course;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => _RecordRow(
    icon: Icons.menu_book_outlined,
    title: course.title,
    subtitle: [
      course.code,
      if (course.semester != null) course.semester!,
      if (course.session != null) course.session!,
    ].join('  |  '),
    trailing: '${course.credits} credits',
    onTap: onTap,
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFE8EAF0)),
    ),
    child: ListTile(
      onTap: onTap,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF0EFFF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: _accent, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: _muted, fontSize: 12),
      ),
      trailing: trailing == null
          ? null
          : Text(
              trailing!,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
    ),
  );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.message,
    this.loading = false,
    this.onRetry,
  });
  final String message;
  final bool loading;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: const Color(0xFFE8EAF0)),
    ),
    child: Column(
      children: [
        if (loading) ...[
          const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted),
        ),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
