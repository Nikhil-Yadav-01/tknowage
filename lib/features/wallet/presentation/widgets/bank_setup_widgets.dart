import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/custom_button.dart';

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
    return CustomButton(
      text: text,
      onPressed: onPressed,
      trailingIcon: icon,
      height: 54,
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
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appThemeColors.cardBorder),
      ),
      child: child,
    );
  }
}

class BankFloatingIllustration extends StatefulWidget {
  const BankFloatingIllustration({super.key});

  @override
  State<BankFloatingIllustration> createState() =>
      _BankFloatingIllustrationState();
}

class _BankFloatingIllustrationState extends State<BankFloatingIllustration>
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedBuilder(
      animation: _float,
      builder: (_, child) {
        return Transform.translate(
          offset: Offset(0, -9 * _float.value),
          child: child,
        );
      },
      child: Center(
        child: Container(
          width: 230,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.secondaryContainer,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.account_balance_rounded,
                size: 112,
                color: colors.primary,
              ),
              Positioned(
                right: 25,
                bottom: 28,
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: colors.surface,
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: colors.primaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BankSecurityBadge extends StatelessWidget {
  const BankSecurityBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: appThemeColors.badgeBackground,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_user, size: 18, color: colors.primary),
            const SizedBox(width: 7),
            Text(
              'Secure and encrypted',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BankBenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const BankBenefitCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BankSection(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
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
