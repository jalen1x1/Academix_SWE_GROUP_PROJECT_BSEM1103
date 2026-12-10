import 'package:edutrack/features/gradebook/domain/import/gradebook_csv_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const importer = GradebookCsvImporter();

  test('parses valid numerical and special-status rows', () {
    const csv = 'student_id,assessment,status,score\nST001,Test,numerical,18\nST002,Test,dna,\n';

    final result = importer.parse(csvContent: csv);

    expect(result.errors, isEmpty);
    expect(result.rows, hasLength(2));
    expect(result.rows.first.status, 'numerical');
    expect(result.rows.first.score, 18);
    expect(result.rows.last.status, 'dna');
  });

  test('rejects invalid status and numerical score', () {
    const csv = 'student_id,assessment,status,score\nST001,Test,failed,\nST002,Test,numerical,-1\n';

    final result = importer.parse(csvContent: csv);

    expect(result.errors, hasLength(2));
    expect(result.rows, isEmpty);
  });

  test('requires the mandatory CSV headers', () {
    final result = importer.parse(csvContent: 'student_id,score\nST001,20\n');

    expect(result.errors, contains('Required columns: student_id, assessment, status.'));
  });
}
