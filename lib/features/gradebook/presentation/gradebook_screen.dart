import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/gradebook_entities.dart';
import 'gradebook_providers.dart';

class GradebookScreen extends ConsumerStatefulWidget {
  const GradebookScreen({
    super.key,
    required this.courseId,
    required this.sessionId,
    required this.semesterId,
  });

  final String courseId;
  final String sessionId;
  final String semesterId;

  @override
  ConsumerState<GradebookScreen> createState() => _GradebookScreenState();
}

class _GradebookScreenState extends ConsumerState<GradebookScreen> {
  bool _loading = true;
  String? _error;
  List<GradebookAssessment> _assessments = const [];
  List<GradebookStudent> _students = const [];
  List<GradebookScore> _scores = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repository = ref.read(gradebookRepositoryProvider);
      final assessments = await repository.listAssessments(
        courseId: widget.courseId,
        sessionId: widget.sessionId,
        semesterId: widget.semesterId,
      );
      final students = await repository.listStudents(
        courseId: widget.courseId,
        sessionId: widget.sessionId,
        semesterId: widget.semesterId,
      );
      final scores = await repository.listScores(
        courseId: widget.courseId,
        sessionId: widget.sessionId,
        semesterId: widget.semesterId,
      );

      if (!mounted) return;
      setState(() {
        _assessments = assessments;
        _students = students;
        _scores = scores;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load this gradebook. Verify course assignment and permissions.';
        _loading = false;
      });
    }
  }

  GradebookScore? _scoreFor(String assessmentId, String registrationId) {
    for (final score in _scores) {
      if (score.assessmentId == assessmentId && score.registrationId == registrationId) {
        return score;
      }
    }
    return null;
  }

  Future<void> _editScore(GradebookStudent student, GradebookAssessment assessment) async {
    final score = _scoreFor(assessment.id, student.registrationId);
    final controller = TextEditingController(
      text: score?.status == 'numerical' ? score?.score?.toStringAsFixed(1) : '',
    );
    var status = score?.status ?? 'missing';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text('${assessment.name} - ${student.fullName}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Result status'),
                    items: const [
                      DropdownMenuItem(value: 'missing', child: Text('Missing score')),
                      DropdownMenuItem(value: 'numerical', child: Text('Numerical score')),
                      DropdownMenuItem(value: 'dna', child: Text('DNA - Did Not Attend')),
                      DropdownMenuItem(value: 'dns', child: Text('DNS - Did Not Submit')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => status = value);
                      }
                    },
                  ),
                  if (status == 'numerical') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Score out of ${assessment.maximumScore.toStringAsFixed(0)}',
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                if (score != null)
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        await ref.read(gradebookRepositoryProvider).deleteScore(
                              assessmentId: assessment.id,
                              registrationId: student.registrationId,
                            );
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (_) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(content: Text('Unable to delete score. Scores may be locked.')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final parsed = status == 'numerical'
                        ? double.tryParse(controller.text.trim())
                        : null;
                    if (status == 'numerical' &&
                        (parsed == null || parsed < 0 || parsed > assessment.maximumScore)) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('Enter a score within the assessment maximum.')),
                      );
                      return;
                    }

                    try {
                      await ref.read(gradebookRepositoryProvider).saveScore(
                            assessmentId: assessment.id,
                            registrationId: student.registrationId,
                            studentId: student.recordId,
                            status: status,
                            score: parsed,
                          );
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(true);
                      }
                    } catch (_) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(content: Text('Unable to save score.')),
                        );
                      }
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (saved == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gradebook')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _assessments.isEmpty
                  ? const Center(child: Text('Configure assessments before entering scores.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _students.length,
                        itemBuilder: (context, index) {
                          final student = _students[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              title: Text(student.fullName),
                              subtitle: Text(student.studentId),
                              children: _assessments.map((assessment) {
                                final score = _scoreFor(assessment.id, student.registrationId);
                                final label = switch (score?.status) {
                                  'numerical' => '${score?.score?.toStringAsFixed(1)} / ${assessment.maximumScore.toStringAsFixed(0)}',
                                  'dna' => 'DNA',
                                  'dns' => 'DNS',
                                  'missing' => 'Missing',
                                  _ => 'Missing',
                                };
                                return ListTile(
                                  title: Text(assessment.name),
                                  subtitle: Text('${assessment.weightPercentage.toStringAsFixed(1)}% weight'),
                                  trailing: Text(label),
                                  onTap: () => _editScore(student, assessment),
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
