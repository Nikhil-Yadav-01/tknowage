import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../domain/models/kyc_status_data.dart';
import 'providers/kyc_status_controller.dart';
import 'widgets/kyc_benefits_card.dart';
import 'widgets/kyc_hero_section.dart';
import 'widgets/kyc_requirements_card.dart';
import 'widgets/kyc_security_footer.dart';
import 'widgets/kyc_status_loading_skeleton.dart';

class KycStatusScreen extends ConsumerWidget {
  const KycStatusScreen({super.key});

  void _startVerification(BuildContext context, KycStatusData data) {
    if (data.canStartVerification) {
      AppNavigator.toKycDocument(context);
    }
  }

  void _showPrivacyPolicy(BuildContext context, String terms) {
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
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => AppNavigator.pop(sheetContext),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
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
      actions: [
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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KycHeroSection(
                title: data.heroTitle,
                subtitle: data.heroSubtitle,
                status: data.status,
              ),
              const SizedBox(height: 32),
              KycRequirementsCard(requirements: data.requirements),
              const SizedBox(height: 16),
              KycBenefitsCard(benefits: data.benefits),
              const SizedBox(height: 28),
              KycSecurityFooter(
                estimatedMinutes: data.estimatedMinutes,
                isGdprCompliant: data.isGdprCompliant,
                canStartVerification: data.canStartVerification,
                isVerified: data.isVerified,
                onStartVerification: () => _startVerification(context, data),
                onShowPrivacyPolicy: () =>
                    _showPrivacyPolicy(context, data.privacyPolicyTerms),
              ),
            ],
          );
        },
      ),
    );
  }
}
