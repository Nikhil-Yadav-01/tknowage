import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'verification_document_screen.dart';
import 'widgets/kyc_benefits_card.dart';
import 'widgets/kyc_hero_section.dart';
import 'widgets/kyc_requirements_card.dart';
import 'widgets/kyc_security_footer.dart';

class KycStatusScreen extends StatelessWidget {
  const KycStatusScreen({super.key});

  void _startVerification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VerificationDocumentScreen(),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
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
                  'The official privacy policy and identity '
                  'processing terms will be available here '
                  'after integration.',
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
                    onPressed: () => Navigator.pop(sheetContext),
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
  Widget build(BuildContext context) {
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 560,
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
      leading: IconButton(
        tooltip: 'Close',
        icon: Icon(Icons.close_rounded, color: colors.primary),
        onPressed: () => Navigator.maybePop(context),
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KycHeroSection(),
          const SizedBox(height: 32),
          const KycRequirementsCard(),
          const SizedBox(height: 16),
          const KycBenefitsCard(),
          const SizedBox(height: 28),
          KycSecurityFooter(
            onStartVerification: () => _startVerification(context),
            onShowPrivacyPolicy: () => _showPrivacyPolicy(context),
          ),
        ],
      ),
    );
  }
}
