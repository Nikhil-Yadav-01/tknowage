import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

class RentalHistoryBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int>? onIndexSelected;

  const RentalHistoryBottomNav({
    super.key,
    this.selectedIndex = 1,
    this.onIndexSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    const navItems = [
      (Icons.auto_stories_outlined, 'Discover'),
      (Icons.history_edu_outlined, 'Rentals'),
      (Icons.storefront_outlined, 'Caf\u00E9s'),
      (Icons.person, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: List.generate(navItems.length, (index) {
              final selected = index == selectedIndex;

              return Expanded(
                child: InkWell(
                  onTap: onIndexSelected != null
                      ? () => onIndexSelected!(index)
                      : null,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        navItems[index].$1,
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        navItems[index].$2,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: selected
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 16,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: selected
                              ? LinearGradient(
                                  colors: [
                                    colors.primaryContainer,
                                    colors.primary,
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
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
