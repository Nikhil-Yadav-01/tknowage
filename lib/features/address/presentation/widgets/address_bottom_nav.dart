import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class AddressBottomNav extends StatelessWidget {
  final int selectedTab;
  final Function(int) onTabSelected;

  const AddressBottomNav({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final secondaryText = colors.onSurfaceVariant;
    final isDark = context.theme.brightness == Brightness.dark;

    const items = [
      (Icons.auto_stories_outlined, 'Library'),
      (Icons.receipt_long_outlined, 'Rentals'),
      (Icons.bookmark_outline, 'Saved'),
      (Icons.person, 'Account'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x16000000),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = selectedTab == index;

              return Expanded(
                child: InkWell(
                  onTap: () => onTabSelected(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: selected
                          ? primary.withAlpha(35)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: selected ? primary : secondaryText,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[index].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: selected ? primary : secondaryText,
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
