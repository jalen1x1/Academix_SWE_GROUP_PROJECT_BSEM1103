import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'analytics_providers.dart';

class AdministratorDashboardScreen extends ConsumerWidget {
  const AdministratorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(institutionalMetricsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrator Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(institutionalMetricsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: metrics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Unable to load institutional metrics.'),
          ),
        ),
        data: (data) {
          final statusValues = <String, int>{
            'Submitted': data.submittedCount,
            'Review': data.awaitingReviewCount,
            'Rejected': data.rejectedCount,
            'Approved': data.approvedCount,
            'Published': data.publishedCount,
          };

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(institutionalMetricsProvider),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: MediaQuery.sizeOf(context).width < 700 ? 2 : 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.35,
                  children: [
                    _MetricCard(label: 'Students', value: data.studentCount),
                    _MetricCard(label: 'Lecturers', value: data.activeLecturerCount),
                    _MetricCard(label: 'Officers', value: data.activeOfficerCount),
                    _MetricCard(label: 'Courses', value: data.courseCount),
                    _MetricCard(label: 'Faculties', value: data.facultyCount),
                    _MetricCard(label: 'Departments', value: data.departmentCount),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Result workflow', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 240,
                          child: BarChart(
                            BarChartData(
                              barGroups: List.generate(statusValues.length, (index) {
                                final value = statusValues.values.elementAt(index);
                                return BarChartGroupData(
                                  x: index,
                                  barRods: [BarChartRodData(toY: value.toDouble())],
                                );
                              }),
                              titlesData: FlTitlesData(
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index < 0 || index >= statusValues.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(statusValues.keys.elementAt(index), style: const TextStyle(fontSize: 10)),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text('$value', style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
