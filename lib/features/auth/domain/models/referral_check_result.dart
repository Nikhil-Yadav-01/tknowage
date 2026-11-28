/// Result returned by live referral code verification (`GET /api/Auth/CheckReferralCode`).
class ReferralCheckResult {
  final bool isValid;
  final String message;

  const ReferralCheckResult({
    required this.isValid,
    this.message = '',
  });
}
