import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/responsive/responsive.dart';

class NavDestinationItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  const NavDestinationItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}

/// Centralized T9A Root Navigation Shell.
///
/// Adapts between bottom navigation bar on compact screens,
/// navigation rail on tablets, and fixed left sidebar on desktop.
class AdaptiveNavigationShell extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavDestinationItem> destinations;
  final Widget body;
  final Widget? mobileBottomNavigation;
  final Widget? drawerHeader;

  const AdaptiveNavigationShell({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.body,
    this.mobileBottomNavigation,
    this.drawerHeader,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, constraints, windowSize) {
        switch (windowSize) {
          case ScreenWindowSize.large:
          case ScreenWindowSize.expanded:
            return _buildDesktopLayout(context);
          case ScreenWindowSize.medium:
            return _buildTabletLayout(context);
          case ScreenWindowSize.compact:
            return _buildMobileLayout(context);
        }
      },
    );
  }

  // Mobile / Compact: Uses provided custom bottom navigation bar
  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: body,
      bottomNavigationBar: mobileBottomNavigation ??
          NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primaryLight,
            destinations: destinations
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(
                      item.selectedIcon ?? item.icon,
                      color: AppColors.primary,
                    ),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
    );
  }

  // Tablet / Medium: Left Navigation Rail with T9A styling
  Widget _buildTabletLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            leading: drawerHeader,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primaryLight,
            selectedIconTheme: const IconThemeData(color: AppColors.primary),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            destinations: destinations
                .map(
                  (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon ?? item.icon),
                    label: Text(item.label),
                  ),
                )
                .toList(),
          ),
          const VerticalDivider(
            thickness: 1,
            width: 1,
            color: Color(0x33BDC8D1),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  // Desktop / Expanded: Left Sidebar with T9A styling
  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Row(
        children: [
          SizedBox(
            width: AppSizes.sidebarWidth,
            child: Material(
              color: Colors.white,
              child: Column(
                children: [
                  ?drawerHeader,
                  Expanded(
                    child: ListView.builder(
                      itemCount: destinations.length,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 10,
                      ),
                      itemBuilder: (context, index) {
                        final item = destinations[index];
                        final isSelected = index == currentIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Material(
                            color: isSelected
                                ? AppColors.primaryLight
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: Icon(
                                isSelected
                                    ? (item.selectedIcon ?? item.icon)
                                    : item.icon,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.bodyText,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.darkText,
                                ),
                              ),
                              onTap: () => onDestinationSelected(index),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(
            thickness: 1,
            width: 1,
            color: Color(0x33BDC8D1),
          ),
          Expanded(
            child: body,
          ),
        ],
      ),
    );
  }
}
