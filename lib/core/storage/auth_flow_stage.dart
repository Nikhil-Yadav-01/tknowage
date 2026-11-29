/// Ordered authentication & verification milestones from first launch through
/// full account authorization.
///
/// Stored per-device for the single active user (`isGuest` is tracked separately
/// for anonymous catalog browsing).
enum AuthFlowStage {
  /// First launch: onboarding screens 1..3 in progress.
  onboarding,

  /// Onboarding finished; user has no active session (Login / Signup).
  unauthenticated,

  /// Account registered; awaiting tap on "Complete KYC" on Signup Step 5.
  authenticatedPendingWelcome,

  /// Authenticated session active; mobile OTP verification pending.
  authenticated,

  /// Mobile OTP verified; Aadhaar KYC step pending.
  phoneOtpVerified,

  /// Aadhaar saved in active draft; PAN KYC step pending.
  aadhaarVerified,

  /// PAN saved in active draft; Bank payout details & full KYC submit pending.
  panVerified,

  /// Phone OTP + full KYC completed/approved; Home & protected routes unlocked.
  fullyAuthorized;

  /// Whether an authenticated user session exists at this stage.
  bool get isAuthenticated => index >= authenticatedPendingWelcome.index;

  /// Whether mobile OTP has been completed.
  bool get isPhoneOtpVerified => index >= phoneOtpVerified.index;

  /// Whether Aadhaar details & images have been completed.
  bool get isAadhaarVerified => index >= aadhaarVerified.index;

  /// Whether PAN details & image have been completed.
  bool get isPanVerified => index >= panVerified.index;

  /// Whether bank details & full multipart KYC submission are completed.
  bool get isBankDetailsSubmitted => index >= fullyAuthorized.index;

  /// Parses a persisted stage name, falling back to [unauthenticated].
  static AuthFlowStage fromStorage(String? value) {
    if (value == null || value.isEmpty) return unauthenticated;
    for (final stage in values) {
      if (stage.name == value) return stage;
    }
    return unauthenticated;
  }
}
