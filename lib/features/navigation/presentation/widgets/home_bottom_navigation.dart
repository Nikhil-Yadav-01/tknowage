// lib/HomeScreen/widgets/home_bottom_navigation.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/design/app_sizes.dart';
import '../../../../core/design/app_radii.dart';
import '../../../../core/utils/context_extensions.dart';

enum HomeNavigationItem { home, explore, myBooks, wallet, profile }

class HomeBottomNavigation extends StatelessWidget {
  final HomeNavigationItem selectedItem;
  final ValueChanged<HomeNavigationItem> onItemSelected;

  const HomeBottomNavigation({
    required this.selectedItem,
    required this.onItemSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.r22),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: AppSizes.bottomNavBarHeight,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            decoration: BoxDecoration(
              color: themeColors.glassSurface,
              border: Border(
                top: BorderSide(color: colors.outlineVariant.withAlpha(80)),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : const Color(0x14000000),
                  blurRadius: 20,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildNavigationItem(
                  context: context,
                  item: HomeNavigationItem.home,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: AppStrings.navHome,
                ),
                _buildNavigationItem(
                  context: context,
                  item: HomeNavigationItem.explore,
                  icon: Icons.explore_outlined,
                  selectedIcon: Icons.explore_rounded,
                  label: AppStrings.navExplore,
                ),
                _buildNavigationItem(
                  context: context,
                  item: HomeNavigationItem.myBooks,
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                  label: AppStrings.navMyBooks,
                ),
                _buildNavigationItem(
                  context: context,
                  item: HomeNavigationItem.wallet,
                  icon: Icons.account_balance_wallet_outlined,
                  selectedIcon: Icons.account_balance_wallet_rounded,
                  label: AppStrings.navWallet,
                ),
                _buildNavigationItem(
                  context: context,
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
    required BuildContext context,
    required HomeNavigationItem item,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final colors = context.colors;
    final bool isSelected = selectedItem == item;
    final Color selectedText = colors.primary;
    final Color unselectedText = colors.onSurfaceVariant;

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
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors.primaryContainer.withAlpha(90)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(30),
                border: isSelected
                    ? Border.all(color: colors.primary.withAlpha(20))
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
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: Icon(
                      isSelected ? selectedIcon : icon,
                      key: ValueKey<bool>(isSelected),
                      color: isSelected ? selectedText : unselectedText,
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
                        color: isSelected ? selectedText : unselectedText,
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
