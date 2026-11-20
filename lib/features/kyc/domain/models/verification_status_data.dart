import 'kyc_status_data.dart';

/// Immutable query parameters for requesting verification status details.
class VerificationStatusQuery {
  final KycReviewStatus? status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;

  const VerificationStatusQuery({
    this.status,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationStatusQuery &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          capturedSelfiePath == other.capturedSelfiePath &&
          submissionConfirmed == other.submissionConfirmed;

  @override
  int get hashCode =>
      status.hashCode ^
      capturedSelfiePath.hashCode ^
      submissionConfirmed.hashCode;
}

/// Domain model representing detailed verification status information.
class VerificationStatusData {
  final KycReviewStatus status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;
  final DateTime? submittedAt;

  const VerificationStatusData({
    this.status = KycReviewStatus.underReview,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
    this.submittedAt,
  });

  String get title {
    if (!submissionConfirmed) return 'Selfie Captured';
    switch (status) {
      case KycReviewStatus.notStarted:
        return 'Not Started';
      case KycReviewStatus.underReview:
        return 'Under Review';
      case KycReviewStatus.verified:
        return 'Verified';
      case KycReviewStatus.rejected:
        return 'Verification Rejected';
    }
  }

  String get description {
    if (!submissionConfirmed) {
      return 'Your selfie was captured on this device. '
          'KYC submission and verification are not connected yet.';
    }
    switch (status) {
      case KycReviewStatus.notStarted:
        return 'Identity verification has not been started yet.';
      case KycReviewStatus.underReview:
        return 'Your documents are being verified. '
            'We will notify you when the review is complete.';
      case KycReviewStatus.verified:
        return 'Your identity verification has been approved.';
      case KycReviewStatus.rejected:
        return 'Information mismatch. Please review and resubmit.';
    }
  }

  bool get isUnderReview => status == KycReviewStatus.underReview;
  bool get isVerified => status == KycReviewStatus.verified;
  bool get isRejected => status == KycReviewStatus.rejected;
  bool get isNotStarted => status == KycReviewStatus.notStarted;

  String get idDocumentStatus =>
      submissionConfirmed ? 'Processing' : 'Not submitted';
  String get selfieMatchStatus =>
      submissionConfirmed ? 'Pending' : 'Not verified';

  VerificationStatusData copyWith({
    KycReviewStatus? status,
    String? capturedSelfiePath,
    bool? submissionConfirmed,
    DateTime? submittedAt,
  }) {
    return VerificationStatusData(
      status: status ?? this.status,
      capturedSelfiePath: capturedSelfiePath ?? this.capturedSelfiePath,
      submissionConfirmed: submissionConfirmed ?? this.submissionConfirmed,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationStatusData &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          capturedSelfiePath == other.capturedSelfiePath &&
          submissionConfirmed == other.submissionConfirmed &&
          submittedAt == other.submittedAt;

  @override
  int get hashCode =>
      status.hashCode ^
      capturedSelfiePath.hashCode ^
      submissionConfirmed.hashCode ^
      submittedAt.hashCode;
}
