import 'package:csv/csv.dart';

class GradebookImportRow {
  const GradebookImportRow({
    required this.rowNumber,
    required this.studentId,
    required this.assessmentName,
    required this.status,
    this.score,
  });

  final int rowNumber;
  final String studentId;
  final String assessmentName;
  final String status;
  final double? score;
}

class GradebookCsvImportResult {
  const GradebookCsvImportResult({
    required this.rows,
    required this.errors,
  });

  final List<GradebookImportRow> rows;
  final List<String> errors;
}

class GradebookCsvImporter {
  const GradebookCsvImporter();

  GradebookCsvImportResult parse({
    required String csvContent,
  }) {
    final matrix = Csv(
      fieldDelimiter: ',',
    ).decoder.convert(csvContent);

    if (matrix.isEmpty) {
      return const GradebookCsvImportResult(rows: [], errors: ['The CSV file is empty.']);
    }

    final normalizedHeaders = matrix.first
        .map((header) => header.toString().trim().toLowerCase())
        .toList();

    final studentIndex = normalizedHeaders.indexOf('student_id');
    final assessmentIndex = normalizedHeaders.indexOf('assessment');
    final statusIndex = normalizedHeaders.indexOf('status');
    final scoreIndex = normalizedHeaders.indexOf('score');

    if (studentIndex < 0 || assessmentIndex < 0 || statusIndex < 0) {
      return const GradebookCsvImportResult(
        rows: [],
        errors: ['Required columns: student_id, assessment, status.'],
      );
    }

    final rows = <GradebookImportRow>[];
    final errors = <String>[];

    for (var index = 1; index < matrix.length; index++) {
      final row = matrix[index];
      final rowNumber = index + 1;

      String valueAt(int columnIndex) {
        if (columnIndex < 0 || columnIndex >= row.length) return '';
        return row[columnIndex].toString().trim();
      }

      final studentId = valueAt(studentIndex);
      final assessmentName = valueAt(assessmentIndex);
      final status = valueAt(statusIndex).toLowerCase();
      final rawScore = scoreIndex >= 0 ? valueAt(scoreIndex) : '';

      if (studentId.isEmpty) {
        errors.add('Row $rowNumber: student_id is missing.');
        continue;
      }
      if (assessmentName.isEmpty) {
        errors.add('Row $rowNumber: assessment is missing.');
        continue;
      }
      if (!{'missing', 'numerical', 'dna', 'dns'}.contains(status)) {
        errors.add('Row $rowNumber: invalid status "$status".');
        continue;
      }

      double? score;
      if (status == 'numerical') {
        score = double.tryParse(rawScore);
        if (score == null) {
          errors.add('Row $rowNumber: numerical status requires a valid score.');
          continue;
        }
        if (score < 0) {
          errors.add('Row $rowNumber: score cannot be negative.');
          continue;
        }
      } else if (rawScore.isNotEmpty) {
        errors.add('Row $rowNumber: special status must not include a score.');
        continue;
      }

      rows.add(GradebookImportRow(
        rowNumber: rowNumber,
        studentId: studentId,
        assessmentName: assessmentName,
        status: status,
        score: score,
      ));
    }

    return GradebookCsvImportResult(rows: rows, errors: errors);
  }
}
