import 'package:flutter/material.dart';
import '../../../../shared/presentation/components/app_choice_chip.dart';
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
    return AppChipBar<MyBooksTab>(
      items: MyBooksTab.values,
      selectedItem: selectedTab,
      labelBuilder: tabLabel,
      onSelected: onTabSelected,
      padding: EdgeInsets.zero,
      spacing: 8,
      height: 46,
    );
  }
}
