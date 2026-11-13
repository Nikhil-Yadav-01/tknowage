// lib/HomeScreen/widgets/home_bottom_navigation.dart

import 'dart:ui';

import 'package:flutter/material.dart';

enum HomeNavigationItem {
  home,
  explore,
  myBooks,
  wallet,
  profile,
}

class HomeBottomNavigation extends StatelessWidget {
  final HomeNavigationItem selectedItem;
  final ValueChanged<HomeNavigationItem> onItemSelected;

  const HomeBottomNavigation({
    required this.selectedItem,
    required this.onItemSelected,
    super.key,
  });

  static const Color _primary = Color(0xFF00658E);
  static const Color _primaryContainer = Color(0xFF35B6F6);
  static const Color _selectedText = Color(0xFF004462);
  static const Color _unselectedText = Color(0xFF3E4850);
  static const Color _outlineVariant = Color(0xFFBDC8D1);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(22),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 18,
            sigmaY: 18,
          ),
          child: Container(
            height: 82,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              border: const Border(
                top: BorderSide(
                  color: Color(0x4DBDC8D1),
                ),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 20,
                  offset: Offset(0, -6),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildNavigationItem(
                  item: HomeNavigationItem.home,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: 'Home',
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.explore,
                  icon: Icons.explore_outlined,
                  selectedIcon: Icons.explore_rounded,
                  label: 'Explore',
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.myBooks,
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                  label: 'My Books',
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.wallet,
                  icon: Icons.account_balance_wallet_outlined,
                  selectedIcon: Icons.account_balance_wallet_rounded,
                  label: 'Wallet',
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.profile,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required HomeNavigationItem item,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final bool isSelected = selectedItem == item;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onItemSelected(item),
            borderRadius: BorderRadius.circular(30),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? _primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
                border: isSelected
                    ? Border.all(
                  color: _primary.withValues(alpha: 0.08),
                )
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: Icon(
                      isSelected ? selectedIcon : icon,
                      key: ValueKey<bool>(isSelected),
                      color: isSelected
                          ? _selectedText
                          : _unselectedText,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        color: isSelected
                            ? _selectedText
                            : _unselectedText,
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}