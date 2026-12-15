import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/external_link_service.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/bank_setup_controller.dart';
import 'widgets/bank_setup_loading_skeleton.dart';
import 'widgets/bank_setup_widgets.dart';

export 'widgets/bank_setup_widgets.dart';

/// Introductory/onboarding screen for connecting a bank account for royalty payouts.
class BankSetupScreen extends ConsumerWidget {
  const BankSetupScreen({super.key});

  void _openBankDetails(BuildContext context) {
    AppNavigator.toBankDetails(context);
  }

  IconData _iconForBenefit(String key) {
    switch (key) {
      case 'security':
        return Icons.security_outlined;
      case 'payments':
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final asyncContent = ref.watch(bankSetupControllerProvider);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Bank Setup',
      maxWidth: 520,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      onRefresh: () => ref.read(bankSetupControllerProvider.notifier).refresh(),
      body: AsyncStateView<BankSetupContent>(
        value: asyncContent,
        loading: const BankSetupLoadingSkeleton(),
        onRetry: () =>
            ref.read(bankSetupControllerProvider.notifier).refresh(),
        builder: (content) {
          return Column(
            children: [
                  const SizedBox(height: 20),
                  const BankFloatingIllustration(),
                  const SizedBox(height: 25),
                  const BankSecurityBadge(),
                  const SizedBox(height: 22),
                  Text(
                    content.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    content.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 25),
                  ...content.benefits.map((benefit) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BankBenefitCard(
                        icon: _iconForBenefit(benefit.iconKey),
                        title: benefit.title,
                        description: benefit.description,
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  BankActionButton(
                    text: 'Setup Bank Account',
                    icon: Icons.chevron_right,
                    onPressed: () => _openBankDetails(context),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    content.termsNotice,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    children: [
                      TextButton(
                        onPressed: () => ref
                            .read(externalLinkServiceProvider)
                            .openUrl(AppLinks.termsUrl),
                        child: const Text(
                          'Terms of Service',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref
                            .read(externalLinkServiceProvider)
                            .openUrl(AppLinks.privacyPolicyUrl),
                        child: const Text(
                          'Privacy Policy',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
      ),
    );
  }
}
