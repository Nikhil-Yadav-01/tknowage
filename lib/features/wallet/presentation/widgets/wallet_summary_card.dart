import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletSummaryCard extends StatelessWidget {
  final String balance;
  final bool isWithdrawing;
  final bool isAddingMoney;
  final VoidCallback onWithdraw;
  final VoidCallback onAddMoney;
  final VoidCallback? onPayoutMethods;

  const WalletSummaryCard({
    super.key,
    required this.balance,
    required this.isWithdrawing,
    required this.isAddingMoney,
    required this.onWithdraw,
    required this.onAddMoney,
    this.onPayoutMethods,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.35)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -70,
            right: -50,
            child: WalletGlowCircle(
              color: colors.primaryContainer.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: WalletGlowCircle(
              color: colors.secondaryContainer.withValues(alpha: 0.14),
            ),
          ),
          Column(
            children: [
              Text(
                'Total Balance',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                balance,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 38,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool vertical = constraints.maxWidth < 430;

                  final Widget withdrawButton = SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: isWithdrawing ? null : onWithdraw,
                      icon: isWithdrawing
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.payments_outlined),
                      label: Text(
                        isWithdrawing ? 'Loading...' : 'Withdraw Funds',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        disabledBackgroundColor:
                            colors.primary.withValues(alpha: 0.65),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  );

                  final Widget addMoneyButton = SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: isAddingMoney ? null : onAddMoney,
                      icon: isAddingMoney
                          ? SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.primary,
                              ),
                            )
                          : const Icon(Icons.add_circle_outline_rounded),
                      label: Text(isAddingMoney ? 'Loading...' : 'Add Money'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.primary,
                        side: BorderSide(color: colors.primary, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  );

                  if (vertical) {
                    return Column(
                      children: [
                        SizedBox(width: double.infinity, child: withdrawButton),
                        const SizedBox(height: 12),
                        SizedBox(width: double.infinity, child: addMoneyButton),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: withdrawButton),
                      const SizedBox(width: 14),
                      Expanded(child: addMoneyButton),
                    ],
                  );
                },
              ),
            ],
          ),
          if (onPayoutMethods != null)
            Positioned(
              top: -8,
              right: -8,
              child: IconButton(
                tooltip: 'Payout Methods',
                onPressed: onPayoutMethods,
                style: IconButton.styleFrom(
                  backgroundColor:
                      colors.primaryContainer.withValues(alpha: 0.45),
                  foregroundColor: colors.primary,
                ),
                icon: const Icon(Icons.account_balance_rounded, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}

class WalletGlowCircle extends StatelessWidget {
  final Color color;

  const WalletGlowCircle({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 35, sigmaY: 35),
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
