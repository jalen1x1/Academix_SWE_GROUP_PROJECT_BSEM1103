import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppealSubmissionScreen extends StatefulWidget {
  const AppealSubmissionScreen({super.key});

  @override
  State<AppealSubmissionScreen> createState() => _AppealSubmissionScreenState();
}

class _AppealSubmissionScreenState extends State<AppealSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  String _category = 'incorrect_score';
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await Supabase.instance.client.rpc('create_student_appeal', params: {
        'p_course_id': null,
        'p_session_id': null,
        'p_semester_id': null,
        'p_category': _category,
        'p_description': _descriptionController.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Appeal submitted.')),
      );
      _descriptionController.clear();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to submit appeal.')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Result Appeal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Appeal category'),
              items: const [
                DropdownMenuItem(value: 'incorrect_score', child: Text('Incorrect score')),
                DropdownMenuItem(value: 'missing_assessment', child: Text('Missing assessment')),
                DropdownMenuItem(value: 'incorrect_grade', child: Text('Incorrect grade')),
                DropdownMenuItem(value: 'incorrect_total', child: Text('Incorrect total')),
                DropdownMenuItem(value: 'missing_course_result', child: Text('Missing course result')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              minLines: 5,
              maxLines: 8,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an appeal description.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Submit appeal'),
            ),
          ],
        ),
      ),
    );
  }
}
