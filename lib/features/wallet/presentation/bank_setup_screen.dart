
import 'package:flutter/material.dart';
import 'bank_details_screen.dart';

const bankPrimary = Color(0xFF00658E);
const bankSky = Color(0xFF35B6F6);
const bankBg = Color(0xFFF6FAFF);
const bankInk = Color(0xFF171C20);
const bankMuted = Color(0xFF3E4850);
const bankOutline = Color(0xFFBDC8D1);

class BankActionButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  const BankActionButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [bankSky, bankPrimary],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    icon,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BankSection extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const BankSection({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
      ),
      child: child,
    );
  }
}

class BankSetupScreen extends StatefulWidget {
  const BankSetupScreen({super.key});

  @override
  State<BankSetupScreen> createState() =>
      _BankSetupScreenState();
}

class _BankSetupScreenState extends State<BankSetupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();

    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _openBankDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BankDetailsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bankBg,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: bankBg,
        foregroundColor: bankPrimary,
        title: const Text(
          'Bank Setup',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                12,
                20,
                28,
              ),
              children: [
                const SizedBox(height: 20),

                // ANIMATED BANK ILLUSTRATION
                AnimatedBuilder(
                  animation: _float,
                  builder: (_, child) {
                    return Transform.translate(
                      offset: Offset(
                        0,
                        -9 * _float.value,
                      ),
                      child: child,
                    );
                  },
                  child: Center(
                    child: Container(
                      width: 230,
                      height: 200,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFE1F3FE),
                      ),
                      child: const Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.account_balance_rounded,
                            size: 112,
                            color: bankPrimary,
                          ),
                          Positioned(
                            right: 25,
                            bottom: 28,
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: bankSky,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // SECURITY BADGE
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEFFD),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 18,
                          color: bankPrimary,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Secure and encrypted',
                          style: TextStyle(
                            color: bankPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Receive Your Book Earnings Automatically',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: bankInk,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Connect your bank account to seamlessly '
                      'withdraw royalties from your café book sales '
                      'and community contributions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: bankMuted,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 25),

                // INSTANT WITHDRAWALS
                _benefit(
                  Icons.payments_outlined,
                  'Instant Withdrawals',
                  'Transfer earnings to your bank account '
                      'after payout processing.',
                ),

                const SizedBox(height: 12),

                // BANK-GRADE PROTECTION
                _benefit(
                  Icons.security_outlined,
                  'Bank-Grade Protection',
                  'Bank information must be encrypted '
                      'and transmitted securely.',
                ),

                const SizedBox(height: 32),

                // SETUP BANK ACCOUNT BUTTON
                BankActionButton(
                  text: 'Setup Bank Account',
                  icon: Icons.chevron_right,
                  onPressed: _openBankDetails,
                ),

                const SizedBox(height: 13),

                const Text(
                  'By continuing, you agree to our Financial Terms',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: bankMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _benefit(
      IconData icon,
      String title,
      String description,
      ) {
    return BankSection(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F5FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: bankPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: bankInk,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: bankMuted,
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
