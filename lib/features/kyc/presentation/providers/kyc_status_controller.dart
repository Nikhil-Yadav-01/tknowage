import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/policies/verification_policy.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/kyc_status_data.dart';
import 'kyc_submission_draft_controller.dart';

/// Riverpod controller managing the identity verification status screen.
class KycStatusController extends AutoDisposeAsyncNotifier<KycStatusData> {
  @override
  FutureOr<KycStatusData> build() async {
    final data = await ref.watch(kycRepositoryProvider).getKycStatus();
    final session = ref.watch(authSessionProvider);
    final user = session.user;
    if (user == null) return data;

    final progress = VerificationPolicy.effectiveProgress(user);
    final policyStatus = VerificationPolicy.resolveKycStatus(user);
    final effectiveStatus =
        (user.verificationProgress != null || user.isKycVerified)
            ? policyStatus
            : data.status;

    final bankUpdated = VerificationPolicy.hasBankDetailsUpdated(user);

    switch (effectiveStatus) {
      case KycReviewStatus.verified:
        return data.copyWith(
          status: KycReviewStatus.verified,
          heroTitle: bankUpdated
              ? 'Identity Verified'
              : 'Bank Details Required',
          heroSubtitle: bankUpdated
              ? 'Your KYC is approved and bank payout details are active. You can rent and list books freely.'
              : 'Your identity KYC is approved! Add your bank payout details to unlock checkout and book listing.',
          rejectionReason: progress.kycRemark,
        );
      case KycReviewStatus.underReview:
        return data.copyWith(
          status: KycReviewStatus.underReview,
          heroTitle: 'Verification Pending',
          heroSubtitle: bankUpdated
              ? 'Your KYC documents are under admin review. You can browse books in the meantime.'
              : 'Your KYC is under review. You can add bank payout details now so you are ready once approved.',
          rejectionReason: progress.kycRemark,
        );
      case KycReviewStatus.rejected:
        return data.copyWith(
          status: KycReviewStatus.rejected,
          heroTitle: 'KYC Verification Rejected',
          heroSubtitle: progress.kycRemark?.trim().isNotEmpty == true
              ? 'Reason: ${progress.kycRemark!.trim()}'
              : 'Your previous verification could not be approved. Please review your documents and re-initiate KYC.',
          rejectionReason: progress.kycRemark,
        );
      case KycReviewStatus.notStarted:
        return data;
    }
  }

  /// Refreshes local KYC status.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Fetches fresh server status from `GET /api/Auth/Profile` and updates status.
  Future<void> refreshFromServer() async {
    await ref
        .read(authSessionProvider.notifier)
        .refreshProfileFromServer(clearErrorSilently: false);
    ref.invalidateSelf();
    await future;
  }

  /// Clears previous incomplete/stale local KYC draft so the user can re-initiate
  /// verification cleanly from Profile without trapping Home navigation.
  void prepareReinitiation() {
    ref.read(kycSubmissionDraftProvider.notifier).reset();
  }
}

/// Provider exposing [KycStatusController].
final kycStatusControllerProvider =
    AsyncNotifierProvider.autoDispose<KycStatusController, KycStatusData>(
  KycStatusController.new,
);
