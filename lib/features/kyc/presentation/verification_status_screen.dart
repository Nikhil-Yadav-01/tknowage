import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../domain/models/kyc_status_data.dart';
import 'widgets/status_activity_card.dart';
import 'widgets/status_illustration.dart';
import 'widgets/status_roadmap_section.dart';

export '../domain/models/kyc_status_data.dart' show KycReviewStatus;

/// UI screen only. `submissionConfirmed` should become true only after
/// a successful KYC API submission, not merely after capturing a selfie.
class VerificationStatusScreen extends StatelessWidget {
  final KycReviewStatus status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;
  final VoidCallback? onExploreBooks;

  const VerificationStatusScreen({
    super.key,
    this.status = KycReviewStatus.underReview,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
    this.onExploreBooks,
  });

  String get _title {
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

  String get _description {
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

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 480,
      padding: const EdgeInsets.fromLTRB(20, 23, 20, 32),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: StatusIllustration()),
          const SizedBox(height: 14),
          Text(
            _title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _description,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              height: 1.6,
              fontSize: 15,
            ),
          ),
          if (capturedSelfiePath != null) ...[
            const SizedBox(height: 12),
            Text(
              'Selfie captured on device',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 26),
          Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primaryContainer, colors.primary],
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(13),
                onTap:
                    onExploreBooks ??
                    () => _showMessage(
                      context,
                      'Connect Explore Books navigation',
                    ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Explore Books',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 33),
          const StatusRoadmapSection(),
          const SizedBox(height: 27),
          StatusActivityCard(submissionConfirmed: submissionConfirmed),
        ],
      ),
    );
  }
}
