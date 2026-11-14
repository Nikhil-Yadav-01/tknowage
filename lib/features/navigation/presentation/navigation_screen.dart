// lib/Navgation/navigation_screen.dart

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/design/app_durations.dart';
import '../../books/presentation/my_books_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../wallet/presentation/wallet_screen.dart';
import '../../explore/presentation/explore_screen.dart';
import 'widgets/home_bottom_navigation.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  HomeNavigationItem _selectedItem = HomeNavigationItem.home;

  void _changeNavigationItem(HomeNavigationItem item) {
    if (_selectedItem == item) return;

    setState(() {
      _selectedItem = item;
    });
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
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: AnimatedSwitcher(
        duration: AppDurations.tabTransition,
        switchInCurve: AppDurations.enterCurve,
        switchOutCurve: AppDurations.exitCurve,
        child: KeyedSubtree(
          key: ValueKey<HomeNavigationItem>(_selectedItem),
          child: _buildSelectedScreen(),
        ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        selectedItem: _selectedItem,
        onItemSelected: _changeNavigationItem,
      ),
    );
  }
}







class _WalletPage extends StatelessWidget {
  const _WalletPage();

  @override
  Widget build(BuildContext context) {
    return const _PagePlaceholder(
      title: 'Wallet',
      subtitle: 'Manage wallet and earnings',
      icon: Icons.account_balance_wallet_rounded,
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return const _PagePlaceholder(
      title: 'Profile',
      subtitle: 'Manage your account',
      icon: Icons.person_rounded,
    );
  }
}

class _PagePlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PagePlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: Color(0x2235B6F6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF00658E),
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF171C20),
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF3E4850),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}