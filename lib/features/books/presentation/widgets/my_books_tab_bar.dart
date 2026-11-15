import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_models.dart';

class MyBooksTabBar extends StatelessWidget {
  final MyBooksTab selectedTab;
  final ValueChanged<MyBooksTab> onTabSelected;

  const MyBooksTabBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  static String tabLabel(MyBooksTab tab) {
    switch (tab) {
      case MyBooksTab.active:
        return 'Active';
      case MyBooksTab.listed:
        return 'Listed';
      case MyBooksTab.purchased:
        return 'Purchased';
      case MyBooksTab.history:
        return 'History';
      case MyBooksTab.wishlist:
        return 'Wishlist';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: MyBooksTab.values.map((tab) {
          final bool selected = selectedTab == tab;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(tabLabel(tab)),
              selected: selected,
              showCheckmark: false,
              selectedColor: colors.surface,
              backgroundColor: colors.surfaceContainerLow,
              side: BorderSide(
                color: selected ? colors.primaryContainer : Colors.transparent,
              ),
              elevation: selected ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              labelStyle: TextStyle(
                color: selected ? colors.primary : colors.outline,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              onSelected: (_) => onTabSelected(tab),
            ),
          );
        }).toList(),
      ),
    );
  }
}
