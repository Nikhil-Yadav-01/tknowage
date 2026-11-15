import 'package:flutter/material.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/context_extensions.dart';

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
    final colors = context.colors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: body,
      bottomNavigationBar:
          mobileBottomNavigation ??
          NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            backgroundColor: colors.surface,
            indicatorColor: colors.primaryContainer,
            destinations: destinations
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(
                      item.selectedIcon ?? item.icon,
                      color: colors.primary,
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
    final colors = context.colors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: currentIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            leading: drawerHeader,
            backgroundColor: colors.surface,
            indicatorColor: colors.primaryContainer,
            selectedIconTheme: IconThemeData(color: colors.primary),
            selectedLabelTextStyle: TextStyle(
              color: colors.primary,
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
          VerticalDivider(
            thickness: 1,
            width: 1,
            color: colors.outlineVariant.withAlpha(51),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  // Desktop / Expanded: Left Sidebar with T9A styling
  Widget _buildDesktopLayout(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Row(
        children: [
          SizedBox(
            width: AppSizes.sidebarWidth,
            child: Material(
              color: colors.surface,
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
                                ? colors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: Icon(
                                isSelected
                                    ? (item.selectedIcon ?? item.icon)
                                    : item.icon,
                                color: isSelected
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? colors.primary
                                      : colors.onSurface,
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
          VerticalDivider(
            thickness: 1,
            width: 1,
            color: colors.outlineVariant.withAlpha(51),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
