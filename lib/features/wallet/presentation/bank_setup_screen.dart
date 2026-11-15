import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'bank_details_screen.dart';
import 'widgets/bank_setup_widgets.dart';

export 'widgets/bank_setup_widgets.dart';

class BankSetupScreen extends StatelessWidget {
  const BankSetupScreen({super.key});

  void _openBankDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BankDetailsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Bank Setup',
      maxWidth: 520,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const BankFloatingIllustration(),
          const SizedBox(height: 25),
          const BankSecurityBadge(),
          const SizedBox(height: 22),
          Text(
            'Receive Your Book Earnings Automatically',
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
            'Connect your bank account to seamlessly '
            'withdraw royalties from your café book sales '
            'and community contributions.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.6),
          ),
          const SizedBox(height: 25),
          const BankBenefitCard(
            icon: Icons.payments_outlined,
            title: 'Instant Withdrawals',
            description:
                'Transfer earnings to your bank account after payout processing.',
          ),
          const SizedBox(height: 12),
          const BankBenefitCard(
            icon: Icons.security_outlined,
            title: 'Bank-Grade Protection',
            description:
                'Bank information must be encrypted and transmitted securely.',
          ),
          const SizedBox(height: 32),
          BankActionButton(
            text: 'Setup Bank Account',
            icon: Icons.chevron_right,
            onPressed: () => _openBankDetails(context),
          ),
          const SizedBox(height: 13),
          Text(
            'By continuing, you agree to our Financial Terms',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
