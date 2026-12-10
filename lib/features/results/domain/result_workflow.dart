enum ResultSubmissionStatus {
  draft,
  submitted,
  underReview,
  rejected,
  approved,
  published,
  archived,
}

class ResultWorkflow {
  const ResultWorkflow._();

  static ResultSubmissionStatus? parse(String value) {
    for (final status in ResultSubmissionStatus.values) {
      if (status.name == value ||
          (status == ResultSubmissionStatus.underReview && value == 'under_review')) {
        return status;
      }
    }
    return null;
  }

  static bool canTransition(
    ResultSubmissionStatus from,
    ResultSubmissionStatus to,
  ) {
    return switch ((from, to)) {
      (ResultSubmissionStatus.draft, ResultSubmissionStatus.submitted) => true,
      (ResultSubmissionStatus.submitted, ResultSubmissionStatus.underReview) => true,
      (ResultSubmissionStatus.submitted, ResultSubmissionStatus.rejected) => true,
      (ResultSubmissionStatus.underReview, ResultSubmissionStatus.rejected) => true,
      (ResultSubmissionStatus.underReview, ResultSubmissionStatus.approved) => true,
      (ResultSubmissionStatus.approved, ResultSubmissionStatus.published) => true,
      (ResultSubmissionStatus.rejected, ResultSubmissionStatus.draft) => true,
      _ => false,
    };
  }
}
