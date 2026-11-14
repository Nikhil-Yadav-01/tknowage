
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'verification_document_screen.dart';
class KycStatusScreen extends StatelessWidget {
  const KycStatusScreen({super.key});

  static const Color primary = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color secondary = AppColors.secondary;
  static const Color background = AppColors.backgroundLight;
  static const Color textColor = AppColors.darkText;
  static const Color secondaryText = AppColors.bodyText;
  static const Color outline = AppColors.outlineVariant;


  void _startVerification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VerificationDocumentScreen(),
      ),
    );
  }


  void _showPrivacyPolicy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Privacy Policy',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'The official privacy policy and identity '
                      'processing terms will be available here '
                      'after integration.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(sheetContext),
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
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(
            Icons.close_rounded,
            color: primary,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'T9A',
          style: TextStyle(
            fontSize: 24,
            color: primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 20),
            decoration: const BoxDecoration(
              color: primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: Color(0xFF004462),
              size: 21,
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Color(0xFFE4E9EE),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              20, 32, 20, 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heroSection(),
                const SizedBox(height: 32),
                _requirementsCard(),
                const SizedBox(height: 16),
                _benefitsCard(),
                const SizedBox(height: 28),
                _securityInformation(),
                const SizedBox(height: 30),
                _verificationButton(context),
                const SizedBox(height: 16),
                _privacyInformation(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // HEADER / HERO
  Widget _heroSection() {
    return Column(
      children: [
        Container(
          height: 108,
          width: 108,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary.withAlpha(18),
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  primaryLight,
                  primary,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x3300658E),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 52,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Verify Your Identity',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: textColor,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Help us keep the T9A community safe '
                'and secure for everyone.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // WHY KYC IS REQUIRED
  Widget _requirementsCard() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.help_outline_rounded,
                color: primary,
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Why is this required?',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _informationRow(
            Icons.real_estate_agent_outlined,
            'Secure Renting & Listing',
            'Prevent fraud and ensure all transactions '
                'are legally protected.',
          ),
          const SizedBox(height: 24),
          _informationRow(
            Icons.payments_outlined,
            'Fast & Guaranteed Payouts',
            'KYC verification is essential for '
                'smooth financial withdrawals.',
          ),
        ],
      ),
    );
  }

  Widget _informationRow(
      IconData icon,
      String title,
      String description,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEAEEF4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 23,
            color: secondary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: const TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // MEMBER BENEFITS
  Widget _benefitsCard() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.star_border_rounded,
                color: primary,
                size: 21,
              ),
              SizedBox(width: 9),
              Text(
                'Member Benefits',
                style: TextStyle(
                  color: primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _benefitItem(
                  Icons.groups_rounded,
                  'Trusted Community',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _benefitItem(
                  Icons.lock_rounded,
                  'Data Protection',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _benefitItem(IconData icon, String title) {
    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: secondary.withAlpha(13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: secondary.withAlpha(26),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 24,
            color: secondary,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // SECURITY NOTE
  Widget _securityInformation() {
    return const Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_outlined,
              color: secondaryText,
              size: 17,
            ),
            SizedBox(width: 6),
            Text(
              'Est. 2 mins',
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_person_outlined,
              color: secondaryText,
              size: 17,
            ),
            SizedBox(width: 6),
            Text(
              'GDPR Compliant',
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // START KYC BUTTON
  Widget _verificationButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryLight,
            primary,
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3300658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _startVerification(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Start Identity Verification',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _privacyInformation(BuildContext context) {
    return Column(
      children: [
        const Text(
          'By starting, you agree to our',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
          ),
        ),
        TextButton(
          onPressed: () => _showPrivacyPolicy(context),
          child: const Text(
            'Privacy Policy and identity processing terms',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primary,
              fontSize: 12,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  // REUSABLE CARD
  Widget _glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
