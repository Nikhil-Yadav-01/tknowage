import '../../../../core/storage/auth_flow_stage.dart';
import '../../../kyc/domain/models/kyc_status_data.dart';
import '../models/auth_user.dart';
import '../models/verification_progress.dart';

/// Specific reason a verified-only action (Checkout, List Book, Rent Again)
/// is currently restricted for the active user.
enum VerificationGateReason {
  unauthenticated,
  kycNotStarted,
  kycPendingApproval,
  kycRejected,
  bankDetailsMissing,
}

/// Centralized, single-source-of-truth verification policy.
///
/// Isolates the temporary server assumption in ONE place:
/// - Currently `GET /api/Auth/Profile` returns only `kyc: null` (not submitted)
///   vs `kyc: {"Status": 0|1|2, "Remark": ...}` without per-step OTP/Aadhaar/PAN/Bank flags.
/// - Therefore, when the server reports `kyc != null` (`pending` / `approved` / `rejected`),
///   this policy treats initial onboarding verification steps as completed and routes straight
///   to Home, while gating high-trust transactions strictly on `Status == approved` AND
///   updated bank details.
/// - When the backend later exposes granular step/bank flags, ONLY `AuthResponseDto`
///   and this file need updating.
class VerificationPolicy {
  VerificationPolicy._();

  /// Resolves granular [VerificationProgress] from [user], falling back cleanly
  /// for legacy test fixtures that set only top-level `isPhoneVerified`/`isKycVerified`.
  static VerificationProgress effectiveProgress(AuthUser? user) {
    if (user == null) return const VerificationProgress();
    final explicit = user.verificationProgress;
    if (explicit != null) {
      return explicit.copyWith(
        isPhoneVerified: explicit.isPhoneVerified || user.isPhoneVerified,
      );
    }

    return VerificationProgress(
      isPhoneVerified: user.isPhoneVerified,
      isAadhaarCompleted: user.isKycVerified,
      isPanCompleted: user.isKycVerified,
      isBankDetailsAdded: user.isKycVerified,
      serverKycStatus: user.isKycVerified
          ? ServerKycStatus.approved
          : ServerKycStatus.notSubmitted,
    );
  }

  /// Resolves the UI [KycReviewStatus] for Profile & KYC Status screens.
  static KycReviewStatus resolveKycStatus(AuthUser? user) {
    final progress = effectiveProgress(user);
    switch (progress.serverKycStatus) {
      case ServerKycStatus.approved:
        return KycReviewStatus.verified;
      case ServerKycStatus.pending:
        return KycReviewStatus.underReview;
      case ServerKycStatus.rejected:
        return KycReviewStatus.rejected;
      case ServerKycStatus.notSubmitted:
        return KycReviewStatus.notStarted;
    }
  }

  /// Whether the user has completed (or bypassed via existing server KYC) the
  /// initial onboarding gate and may access the Home shell.
  static bool canAccessHome(AuthUser? user, {AuthFlowStage? localStage}) {
    if (user == null) return false;
    final progress = effectiveProgress(user);

    // Server already has a KYC record (Pending=0, Approved=1, or Rejected=2):
    // never force user back into OTP/Aadhaar/PAN/Bank loops; let them enter Home.
    if (progress.serverKycStatus != ServerKycStatus.notSubmitted) {
      return true;
    }

    // Fresh user (`kyc == null`): entered Home only after finishing mandatory Aadhaar
    // (and optional PAN/Bank) locally on this device.
    if (progress.isAadhaarCompleted &&
        (progress.isBankDetailsAdded || progress.isBankDetailsSkipped)) {
      return true;
    }

    if (localStage != null && localStage.canAccessHome && user.isPhoneVerified) {
      return true;
    }

    return user.isPhoneVerified && user.isKycVerified;
  }

  /// Whether bank payout details are considered updated and ready for transactions.
  static bool hasBankDetailsUpdated(AuthUser? user) {
    if (user == null) return false;
    final progress = effectiveProgress(user);
    if (progress.isBankDetailsSkipped && !progress.isBankDetailsAdded) {
      return false;
    }
    if (progress.isBankDetailsAdded) return true;

    // Temporary server assumption: approved server KYC implies bank details were
    // submitted alongside KYC unless explicitly skipped on this device.
    return progress.serverKycStatus == ServerKycStatus.approved &&
        !progress.isBankDetailsSkipped;
  }

  /// Derives the authoritative [AuthFlowStage] for [user].
  static AuthFlowStage resolveFlowStage(
    AuthUser? user, {
    AuthFlowStage? localStage,
    bool allowSignupCompletion = false,
    bool hasCompletedOnboarding = true,
  }) {
    if (user == null) {
      return hasCompletedOnboarding
          ? AuthFlowStage.unauthenticated
          : AuthFlowStage.onboarding;
    }

    final progress = effectiveProgress(user);

    if (canAccessHome(user, localStage: localStage)) {
      return evaluateVerifiedActionGate(user) == null
          ? AuthFlowStage.fullyAuthorized
          : AuthFlowStage.homeLimited;
    }

    if (!progress.isPhoneVerified &&
        (allowSignupCompletion ||
            localStage == AuthFlowStage.authenticatedPendingWelcome)) {
      return AuthFlowStage.authenticatedPendingWelcome;
    }

    if (!progress.isPhoneVerified) {
      return AuthFlowStage.authenticated;
    }

    if (progress.isPanCompleted || progress.isPanSkipped) {
      return AuthFlowStage.panVerified;
    }

    if (progress.isAadhaarCompleted) {
      return AuthFlowStage.aadhaarVerified;
    }

    if (localStage != null &&
        localStage.index >= AuthFlowStage.phoneOtpVerified.index &&
        localStage.index <= AuthFlowStage.panVerified.index) {
      return localStage;
    }

    return AuthFlowStage.phoneOtpVerified;
  }

  /// Returns `null` when [user] has full transaction clearance (`Status == Approved`
  /// AND bank details updated); otherwise returns the exact blocking reason.
  static VerificationGateReason? evaluateVerifiedActionGate(AuthUser? user) {
    if (user == null) return VerificationGateReason.unauthenticated;
    final progress = effectiveProgress(user);

    switch (progress.serverKycStatus) {
      case ServerKycStatus.notSubmitted:
        return VerificationGateReason.kycNotStarted;
      case ServerKycStatus.pending:
        if (!hasBankDetailsUpdated(user)) {
          return VerificationGateReason.bankDetailsMissing;
        }
        return VerificationGateReason.kycPendingApproval;
      case ServerKycStatus.rejected:
        return VerificationGateReason.kycRejected;
      case ServerKycStatus.approved:
        if (!hasBankDetailsUpdated(user)) {
          return VerificationGateReason.bankDetailsMissing;
        }
        return null;
    }
  }

  static bool canCheckout(AuthUser? user) =>
      evaluateVerifiedActionGate(user) == null;

  static bool canListBook(AuthUser? user) =>
      evaluateVerifiedActionGate(user) == null;

  static bool canRentAgain(AuthUser? user) =>
      evaluateVerifiedActionGate(user) == null;

  /// Short subtitle suitable for Profile -> "My KYC Status" tile.
  static String profileStatusLabel(AuthUser? user) {
    final progress = effectiveProgress(user);
    switch (progress.serverKycStatus) {
      case ServerKycStatus.approved:
        return hasBankDetailsUpdated(user)
            ? 'Verified & Approved'
            : 'Bank Details Required';
      case ServerKycStatus.pending:
        return hasBankDetailsUpdated(user)
            ? 'Pending Admin Approval'
            : 'Pending Approval (Add Bank Details)';
      case ServerKycStatus.rejected:
        return 'Rejected — Tap to Re-verify';
      case ServerKycStatus.notSubmitted:
        return progress.isAadhaarCompleted
            ? 'Action Required — Submit KYC'
            : 'Not Verified — Complete KYC';
    }
  }

  /// Clear actionable restriction message shown before blocked transactions.
  static String restrictionMessageFor(
    AuthUser? user, {
    required String actionLabel,
  }) {
    final progress = effectiveProgress(user);
    final reason = evaluateVerifiedActionGate(user);
    switch (reason) {
      case VerificationGateReason.unauthenticated:
        return 'Please sign in and complete KYC verification to $actionLabel.';
      case VerificationGateReason.kycNotStarted:
        return 'Please complete Aadhaar KYC & bank details verification to $actionLabel.';
      case VerificationGateReason.kycPendingApproval:
        final remark = progress.kycRemark?.trim();
        final suffix =
            (remark != null && remark.isNotEmpty) ? ' ($remark)' : '';
        return 'Your KYC is currently pending admin approval$suffix. You can browse freely now; $actionLabel will unlock once approved.';
      case VerificationGateReason.kycRejected:
        final remark = progress.kycRemark?.trim();
        final suffix =
            (remark != null && remark.isNotEmpty) ? ': $remark' : '';
        return 'Your KYC verification was rejected$suffix. Please re-initiate KYC from Profile to $actionLabel.';
      case VerificationGateReason.bankDetailsMissing:
        return 'Please update your bank payout details and complete KYC verification before you $actionLabel.';
      case null:
        return '';
    }
  }
}
