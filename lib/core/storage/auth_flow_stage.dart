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

  /// PAN saved or skipped; Bank payout details step (optional) next.
  panVerified,

  /// Entered Home without full transaction clearance (e.g. KYC Status 0/2 or skipped Bank):
  /// Home & catalog browse unlocked, while Checkout / Listing / Rent Again are restricted.
  homeLimited,

  /// Phone OTP + Aadhaar KYC + Bank details approved (`Status == 1`); full access unlocked.
  fullyAuthorized;

  /// Whether an authenticated user session exists at this stage.
  bool get isAuthenticated => index >= authenticatedPendingWelcome.index;

  /// Whether mobile OTP has been completed.
  bool get isPhoneOtpVerified => index >= phoneOtpVerified.index;

  /// Whether Aadhaar details & images have been completed.
  bool get isAadhaarVerified => index >= aadhaarVerified.index;

  /// Whether PAN step has been completed or skipped.
  bool get isPanVerified => index >= panVerified.index;

  /// Whether user has cleared initial onboarding and may access the Home shell.
  bool get canAccessHome => this == homeLimited || this == fullyAuthorized;

  /// Whether user has full KYC approval + bank details for protected transactions.
  bool get isFullTransactionAuthorized => this == fullyAuthorized;

  /// Compatibility getter indicating onboarding KYC flow has reached Home.
  bool get isBankDetailsSubmitted => index >= homeLimited.index;

  /// Parses a persisted stage name, falling back to [unauthenticated].
  static AuthFlowStage fromStorage(String? value) {
    if (value == null || value.isEmpty) return unauthenticated;
    for (final stage in values) {
      if (stage.name == value) return stage;
    }
    return unauthenticated;
  }
}
