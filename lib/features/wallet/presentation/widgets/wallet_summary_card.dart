import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletSummaryCard extends StatelessWidget {
  final String title;
  final String balance;
  final String? subtitle;
  final bool isWithdrawing;
  final bool isAddingMoney;
  final VoidCallback? onWithdraw;
  final VoidCallback? onAddMoney;
  final VoidCallback? onPayoutMethods;

  const WalletSummaryCard({
    super.key,
    this.title = 'Total Balance',
    required this.balance,
    this.subtitle,
    this.isWithdrawing = false,
    this.isAddingMoney = false,
    this.onWithdraw,
    this.onAddMoney,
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
                title,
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
              if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (onWithdraw != null || onAddMoney != null) ...[
                const SizedBox(height: 28),
                _WalletActionButtons(
                  isWithdrawing: isWithdrawing,
                  isAddingMoney: isAddingMoney,
                  onWithdraw: onWithdraw,
                  onAddMoney: onAddMoney,
                ),
              ],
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

class _WalletActionButtons extends StatelessWidget {
  final bool isWithdrawing;
  final bool isAddingMoney;
  final VoidCallback? onWithdraw;
  final VoidCallback? onAddMoney;

  const _WalletActionButtons({
    required this.isWithdrawing,
    required this.isAddingMoney,
    this.onWithdraw,
    this.onAddMoney,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool vertical = constraints.maxWidth < 430;

        final Widget? withdrawButton = onWithdraw == null
            ? null
            : SizedBox(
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
                  label: Text(isWithdrawing ? 'Loading...' : 'Withdraw Funds'),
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

        final Widget? addMoneyButton = onAddMoney == null
            ? null
            : SizedBox(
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

        final buttons = <Widget>[
          ?withdrawButton,
          ?addMoneyButton,
        ];
        if (buttons.isEmpty) return const SizedBox.shrink();
        if (buttons.length == 1) {
          return SizedBox(width: double.infinity, child: buttons.first);
        }

        if (vertical) {
          return Column(
            children: [
              SizedBox(width: double.infinity, child: buttons[0]),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: buttons[1]),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: buttons[0]),
            const SizedBox(width: 14),
            Expanded(child: buttons[1]),
          ],
        );
      },
    );
  }
}
