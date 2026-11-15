import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletBottomNav extends StatelessWidget {
  final ValueChanged<int> onTabSelected;

  const WalletBottomNav({super.key, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.menu_book_outlined, 'Market'),
      (Icons.account_balance_wallet, 'Wallet'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = index == 2;

              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onTabSelected(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.primaryContainer.withAlpha(75)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                          size: 23,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[index].$2,
                          style: TextStyle(
                            color: selected
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
