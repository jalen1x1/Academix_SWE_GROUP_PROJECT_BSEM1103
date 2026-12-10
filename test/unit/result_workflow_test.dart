import 'package:edutrack/features/results/domain/result_workflow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts the valid lecturer and officer transitions', () {
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.draft,
        ResultSubmissionStatus.submitted,
      ),
      isTrue,
    );
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.underReview,
        ResultSubmissionStatus.approved,
      ),
      isTrue,
    );
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.approved,
        ResultSubmissionStatus.published,
      ),
      isTrue,
    );
  });

  test('rejects silent or skipped transitions', () {
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.draft,
        ResultSubmissionStatus.published,
      ),
      isFalse,
    );
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.published,
        ResultSubmissionStatus.approved,
      ),
      isFalse,
    );
  });

  test('requires a rejected result to reopen as draft', () {
    expect(
      ResultWorkflow.canTransition(
        ResultSubmissionStatus.rejected,
        ResultSubmissionStatus.draft,
      ),
      isTrue,
    );
  });
}
