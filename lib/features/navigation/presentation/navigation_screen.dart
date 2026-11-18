// lib/Navgation/navigation_screen.dart

import 'package:flutter/material.dart';

import '../../../core/design/app_durations.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../shared/presentation/shells/adaptive_navigation_shell.dart';
import '../../books/presentation/my_books_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../../explore/presentation/explore_screen.dart';
import 'widgets/home_bottom_navigation.dart';

class NavigationScreen extends StatefulWidget {
  final HomeNavigationItem initialItem;

  const NavigationScreen({
    super.key,
    this.initialItem = HomeNavigationItem.home,
  });

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  late HomeNavigationItem _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialItem;
  }

  @override
  void didUpdateWidget(covariant NavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialItem != oldWidget.initialItem) {
      _selectedItem = widget.initialItem;
    }
  }

  void _changeNavigationItem(HomeNavigationItem item) {
    if (_selectedItem == item) return;

    setState(() {
      _selectedItem = item;
    });

    switch (item) {
      case HomeNavigationItem.home:
        AppNavigator.toHome(context, clearStack: false);
        break;
      case HomeNavigationItem.explore:
        AppNavigator.toExplore(context);
        break;
      case HomeNavigationItem.myBooks:
        AppNavigator.toMyBooks(context);
        break;
      case HomeNavigationItem.wallet:
        AppNavigator.toWallet(context);
        break;
      case HomeNavigationItem.profile:
        AppNavigator.toProfile(context);
        break;
    }
  }

  Widget _buildSelectedScreen() {
    switch (_selectedItem) {
      case HomeNavigationItem.home:
        return const HomeScreen();

      case HomeNavigationItem.explore:
        return const ExploreScreen();

      case HomeNavigationItem.myBooks:
        return const MyBooksScreen();

      case HomeNavigationItem.wallet:
        return const WalletScreen();

      case HomeNavigationItem.profile:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveNavigationShell(
      currentIndex: _selectedItem.index,
      onDestinationSelected: (index) {
        _changeNavigationItem(HomeNavigationItem.values[index]);
      },
      destinations: const [
        NavDestinationItem(
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          label: 'Home',
        ),
        NavDestinationItem(
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore_rounded,
          label: 'Explore',
        ),
        NavDestinationItem(
          icon: Icons.book_outlined,
          selectedIcon: Icons.menu_book_rounded,
          label: 'My Books',
        ),
        NavDestinationItem(
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet_rounded,
          label: 'Wallet',
        ),
        NavDestinationItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'Profile',
        ),
      ],
      mobileBottomNavigation: HomeBottomNavigation(
        selectedItem: _selectedItem,
        onItemSelected: _changeNavigationItem,
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.tabTransition,
        switchInCurve: AppDurations.enterCurve,
        switchOutCurve: AppDurations.exitCurve,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            fit: StackFit.expand,
            children: [...previousChildren, ?currentChild],
          );
        },
        child: KeyedSubtree(
          key: ValueKey<HomeNavigationItem>(_selectedItem),
          child: _buildSelectedScreen(),
        ),
      ),
    );
  }
}
