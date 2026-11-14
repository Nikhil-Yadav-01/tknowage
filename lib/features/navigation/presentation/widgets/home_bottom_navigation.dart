// lib/HomeScreen/widgets/home_bottom_navigation.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/design/app_sizes.dart';
import '../../../../core/design/app_radii.dart';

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

  static const Color _primary = AppColors.primary;
  static const Color _primaryContainer = AppColors.primaryLight;
  static const Color _selectedText = AppColors.secondaryDark;
  static const Color _unselectedText = AppColors.bodyText;
  static const Color _outlineVariant = AppColors.outlineVariant;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.r22),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 18,
            sigmaY: 18,
          ),
          child: Container(
            height: AppSizes.bottomNavBarHeight,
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
                  label: AppStrings.navHome,
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.explore,
                  icon: Icons.explore_outlined,
                  selectedIcon: Icons.explore_rounded,
                  label: AppStrings.navExplore,
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.myBooks,
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                  label: AppStrings.navMyBooks,
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.wallet,
                  icon: Icons.account_balance_wallet_outlined,
                  selectedIcon: Icons.account_balance_wallet_rounded,
                  label: AppStrings.navWallet,
                ),
                _buildNavigationItem(
                  item: HomeNavigationItem.profile,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  label: AppStrings.navProfile,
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
            borderRadius: BorderRadius.circular(AppRadii.r30),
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