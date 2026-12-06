import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../features/auth/domain/models/auth_user.dart';
import '../../../features/auth/domain/policies/verification_policy.dart';

/// Displays an actionable dialog explaining why a verified-only action
/// (Checkout, Book Listing, Rent Again) is currently restricted and deep-links
/// cleanly to the exact missing step (Bank Details, KYC Re-initiation, KYC Status, or Login).
Future<void> showVerificationRequiredDialog(
  BuildContext context, {
  required AuthUser? user,
  required String actionLabel,
}) {
  final reason = VerificationPolicy.evaluateVerifiedActionGate(user);
  if (reason == null) return Future.value();

  final message = VerificationPolicy.restrictionMessageFor(
    user,
    actionLabel: actionLabel,
  );
  final spec = _DialogSpec.fromReason(reason);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Icon(spec.icon, color: spec.color(colors), size: 46),
        title: Text(
          spec.title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => AppNavigator.pop(dialogContext),
            child: const Text('Not Now'),
          ),
          FilledButton(
            onPressed: () {
              AppNavigator.pop(dialogContext);
              _navigateForReason(context, reason);
            },
            child: Text(spec.primaryLabel),
          ),
        ],
      );
    },
  );
}

void _navigateForReason(BuildContext context, VerificationGateReason reason) {
  switch (reason) {
    case VerificationGateReason.unauthenticated:
      AppNavigator.toLogin(context);
      return;
    case VerificationGateReason.kycNotStarted:
      AppNavigator.toKycAadhaar(context);
      return;
    case VerificationGateReason.kycPendingApproval:
    case VerificationGateReason.kycRejected:
      AppNavigator.toKycStatus(context);
      return;
    case VerificationGateReason.bankDetailsMissing:
      AppNavigator.toKycBankDetails(context);
      return;
  }
}

/// Inline status notice banner displayed on Cart / Checkout / My Books when
/// the user is in `homeLimited` mode or missing bank details.
class VerificationRestrictionBanner extends StatelessWidget {
  final AuthUser? user;
  final String actionLabel;

  const VerificationRestrictionBanner({
    super.key,
    required this.user,
    required this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final reason = VerificationPolicy.evaluateVerifiedActionGate(user);
    if (reason == null) return const SizedBox.shrink();

    final colors = context.colors;
    final spec = _DialogSpec.fromReason(reason);
    final accent = spec.color(colors);
    final message = VerificationPolicy.restrictionMessageFor(
      user,
      actionLabel: actionLabel,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(spec.icon, color: accent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.title,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => _navigateForReason(context, reason),
                  child: Text(spec.primaryLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogSpec {
  final String title;
  final String primaryLabel;
  final IconData icon;
  final bool isError;

  const _DialogSpec({
    required this.title,
    required this.primaryLabel,
    required this.icon,
    this.isError = false,
  });

  Color color(ColorScheme colors) => isError ? colors.error : colors.primary;

  factory _DialogSpec.fromReason(VerificationGateReason reason) {
    switch (reason) {
      case VerificationGateReason.unauthenticated:
        return const _DialogSpec(
          title: 'Sign In & Verify Required',
          primaryLabel: 'Go to Login',
          icon: Icons.login_rounded,
        );
      case VerificationGateReason.kycNotStarted:
        return const _DialogSpec(
          title: 'KYC Verification Required',
          primaryLabel: 'Complete KYC',
          icon: Icons.verified_user_outlined,
        );
      case VerificationGateReason.kycPendingApproval:
        return const _DialogSpec(
          title: 'KYC Approval Pending',
          primaryLabel: 'View KYC Status',
          icon: Icons.hourglass_top_rounded,
        );
      case VerificationGateReason.kycRejected:
        return const _DialogSpec(
          title: 'KYC Verification Rejected',
          primaryLabel: 'Re-initiate KYC',
          icon: Icons.error_outline_rounded,
          isError: true,
        );
      case VerificationGateReason.bankDetailsMissing:
        return const _DialogSpec(
          title: 'Bank Details Required',
          primaryLabel: 'Add Bank Details',
          icon: Icons.account_balance_outlined,
        );
    }
  }
}
