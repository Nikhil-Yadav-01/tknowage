import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/external_link_service.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../../auth/domain/models/verification_progress.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/kyc_status_data.dart';
import 'providers/kyc_status_controller.dart';
import 'widgets/kyc_benefits_card.dart';
import 'widgets/kyc_hero_section.dart';
import 'widgets/kyc_requirements_card.dart';
import 'widgets/kyc_security_footer.dart';
import 'widgets/kyc_status_loading_skeleton.dart';

class KycStatusScreen extends ConsumerWidget {
  const KycStatusScreen({super.key});

  void _startVerification(
    BuildContext context,
    WidgetRef ref,
    KycStatusData data,
  ) {
    if (!data.canStartVerification) return;
    if (data.isRejected) {
      ref.read(kycStatusControllerProvider.notifier).prepareReinitiation();
      AppNavigator.toKycAadhaar(context);
      return;
    }
    AppNavigator.toKycDocument(context);
  }

  Future<void> _refreshFromServer(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(kycStatusControllerProvider.notifier).refreshFromServer();
      if (!context.mounted) return;
      context.showSuccessSnackBar('KYC status refreshed');
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  void _showPrivacyPolicy(BuildContext context, WidgetRef ref, String terms) {
    final colors = context.colors;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  terms,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () => ref
                          .read(externalLinkServiceProvider)
                          .openUrl(AppLinks.privacyPolicyUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Full Privacy Policy'),
                    ),
                    TextButton.icon(
                      onPressed: () => ref
                          .read(externalLinkServiceProvider)
                          .openUrl(AppLinks.termsUrl),
                      icon: const Icon(Icons.description_outlined, size: 16),
                      label: const Text('Terms of Service'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => AppNavigator.pop(sheetContext),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kycStatusControllerProvider);
    final authUser = ref.watch(authSessionProvider).user;
    final progress = VerificationPolicy.effectiveProgress(authUser);
    final bankUpdated = VerificationPolicy.hasBankDetailsUpdated(authUser);
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 560,
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      leading: IconButton(
        tooltip: 'Close',
        icon: Icon(Icons.close_rounded, color: colors.primary),
        onPressed: () => AppNavigator.maybePop(context),
      ),
      onRefresh: authUser != null ? () => _refreshFromServer(context, ref) : null,
      actions: [
        IconButton(
          tooltip: 'Refresh KYC Status',
          icon: Icon(Icons.refresh_rounded, color: colors.primary),
          onPressed: () => _refreshFromServer(context, ref),
        ),
        Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.shield_rounded, color: colors.primary, size: 21),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      body: AsyncStateView<KycStatusData>(
        value: state,
        onRetry: () => ref.read(kycStatusControllerProvider.notifier).refresh(),
        loading: const KycStatusLoadingSkeleton(),
        builder: (data) {
          final hasAuthUser = authUser != null;
          final showMissingBankCard = hasAuthUser &&
              !bankUpdated &&
              (progress.serverKycStatus == ServerKycStatus.approved ||
                  progress.serverKycStatus == ServerKycStatus.pending);
          final needsBankAfterApproval =
              hasAuthUser && data.isVerified && !bankUpdated;
          final actionLabel = data.isRejected
              ? 'Re-initiate KYC Verification'
              : (needsBankAfterApproval ? 'Add Bank Details' : null);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KycHeroSection(
                title: data.heroTitle,
                subtitle: data.heroSubtitle,
                status: data.status,
              ),
              if (data.isRejected) ...[
                const SizedBox(height: 20),
                _KycNoticeBanner(
                  color: colors.error,
                  icon: Icons.error_outline_rounded,
                  title: 'Verification Not Approved',
                  message: (data.rejectionReason?.trim().isNotEmpty == true)
                      ? 'Server remark: ${data.rejectionReason!.trim()}'
                      : 'You can continue browsing books freely. Re-initiate KYC when ready to unlock checkout and book listing.',
                ),
              ] else if (data.isUnderReview) ...[
                const SizedBox(height: 20),
                _KycNoticeBanner(
                  color: colors.primary,
                  icon: Icons.hourglass_top_rounded,
                  title: 'Admin Review In Progress',
                  message: (data.rejectionReason?.trim().isNotEmpty == true)
                      ? 'Current status: ${data.rejectionReason!.trim()}. Browse books freely; checkout unlocks once approved.'
                      : 'Browse books freely while admin reviews your KYC. Checkout & book listing unlock after approval.',
                ),
              ],
              if (showMissingBankCard) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Bank Payout Details Pending',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your bank details are required before placing a checkout order or listing a book.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => AppNavigator.toKycBankDetails(context),
                        icon: const Icon(Icons.account_balance_outlined),
                        label: const Text('Add / Update Bank Details'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              KycRequirementsCard(requirements: data.requirements),
              const SizedBox(height: 16),
              KycBenefitsCard(benefits: data.benefits),
              const SizedBox(height: 28),
              KycSecurityFooter(
                estimatedMinutes: data.estimatedMinutes,
                isGdprCompliant: data.isGdprCompliant,
                canStartVerification:
                    data.canStartVerification || needsBankAfterApproval,
                isVerified: data.isVerified && (!hasAuthUser || bankUpdated),
                actionLabelOverride: actionLabel,
                onStartVerification: () {
                  if (needsBankAfterApproval) {
                    AppNavigator.toKycBankDetails(context);
                    return;
                  }
                  _startVerification(context, ref, data);
                },
                onShowPrivacyPolicy: () =>
                    _showPrivacyPolicy(context, ref, data.privacyPolicyTerms),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KycNoticeBanner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String message;

  const _KycNoticeBanner({
    required this.color,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
