// lib/ProfileScreen/screens/profile_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tknowage/wallet&payout/wallet_payouts_screen.dart';
import '../../rentalscreen/rentalhistoryscreen.dart';
import 'package:tknowage/adressscreen/savedaddressesscreen.dart.dart';
import 'package:tknowage/kycscreen/kyc_status_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _primary = Color(0xFF00658E);
  static const Color _primaryContainer = Color(0xFF35B6F6);
  static const Color _secondary = Color(0xFF006495);
  static const Color _background = Color(0xFFF6FAFF);
  static const Color _surfaceContainer = Color(0xFFEAEFF4);
  static const Color _surfaceContainerLow = Color(0xFFF0F4F9);
  static const Color _surfaceContainerHigh = Color(0xFFE4E9EE);
  static const Color _outline = Color(0xFF6E7881);
  static const Color _outlineVariant = Color(0xFFBDC8D1);
  static const Color _onSurface = Color(0xFF171C20);
  static const Color _onSurfaceVariant = Color(0xFF3E4850);
  static const Color _error = Color(0xFFBA1A1A);
  static const Color _errorContainer = Color(0xFFFFDAD6);

  static const String _profileImage =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDWX0LCPJSxPSCpTIiw2HOBt-oGBlh8X4jpcbmjD5ISWmiewTwmh_sl78Mkr8R67QIHknEu5gLw8W4W4L6I5ml8nHVn7LEH3J7e6BZ1LzSVMyPDgsdrpMGe2CErTBTpvzBDs3M8Y7qhKnPmdjdc_Fz-MUxHD8Z11aDP1AoYRUMxd4PUJS_wZVTllfC9SdAxp55_YJnw3u3acVwXfCrsQ00iR1NLdFl92pG2Hanbi9lDV7WuRBmVi0Aj6A';

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openEditProfile() {
    final TextEditingController nameController =
    TextEditingController(text: 'Alex Rivers');

    final TextEditingController emailController =
    TextEditingController(text: 'alex.rivers@example.com');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: _outlineVariant,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Edit Profile',
                    style: TextStyle(
                      color: _onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                      ),
                      filled: true,
                      fillColor: _surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                      ),
                      filled: true,
                      fillColor: _surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _showMessage('Profile updated');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
    });
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: _error,
            size: 34,
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: _onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from your account?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _onSurfaceVariant,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showMessage('Logout confirmed');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  24,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 700,
                    ),
                    child: Column(
                      children: [
                        _buildProfileHeader(),
                        const SizedBox(height: 28),
                        _buildStatistics(),
                        const SizedBox(height: 24),
                        _buildAccountSettings(),
                        const SizedBox(height: 20),
                        _buildPreferences(),
                        const SizedBox(height: 24),
                        const Text(
                          'T9A Book Rentals • Version 1.0.2',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _outline,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x33BDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  _showMessage('Menu clicked');
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: _onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'T9A',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _primaryContainer,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    _profileImage,
                    fit: BoxFit.cover,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return const ColoredBox(
                        color: _surfaceContainer,
                        child: Icon(
                          Icons.person_rounded,
                          color: _primary,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _primaryContainer,
                  width: 4,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  _profileImage,
                  fit: BoxFit.cover,
                  errorBuilder: (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return const ColoredBox(
                      color: _surfaceContainer,
                      child: Icon(
                        Icons.person_rounded,
                        color: _primary,
                        size: 52,
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 4,
                child: InkWell(
                  onTap: _openEditProfile,
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.edit_outlined,
                      color: _primary,
                      size: 19,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -3,
              bottom: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _secondary,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: const Text(
                  'PRO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Alex Rivers',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _onSurface,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_rounded,
              color: _primary,
              size: 17,
            ),
            SizedBox(width: 5),
            Text(
              'Premium Member',
              style: TextStyle(
                color: _primary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        const Expanded(
          child: _ProfileStatCard(
            value: '12',
            title: 'Books Rented',
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: _ProfileStatCard(
            value: '5',
            title: 'Books Listed',
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: _ProfileStatCard(
            value: '₹1,240',
            title: 'Earned',
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSettings() {
    return _SettingsSection(
      title: 'Account Settings',
      children: [
        _SettingsTile(
          icon: Icons.person_outline_rounded,
          title: 'Personal Information',
          onTap: _openEditProfile,
        ),

        _SettingsTile(
          icon: Icons.how_to_reg_outlined,
          title: 'My KYC Status',
          subtitle: 'Verified',
          subtitleIcon: Icons.check_circle_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const KycStatusScreen(),
              ),
            );
          },
        ),


        _SettingsTile(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Wallet & Payouts',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WalletPayoutsScreen(),
              ),
            );
          },
        ),


        _SettingsTile(
          icon: Icons.menu_book_outlined,
          title: 'Rental History',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RentalHistoryScreen(),
              ),
            );
          },
        ),
        _SettingsTile(
          icon: Icons.location_on_outlined,
          title: 'Saved Addresses',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SavedAddressesScreen(),
              ),
            );
          },
        ),

      ],
    );
  }

  Widget _buildPreferences() {
    return _SettingsSection(
      title: 'Preferences',
      children: [
        _SettingsSwitchTile(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          value: _notificationsEnabled,
          onChanged: (value) {
            setState(() {
              _notificationsEnabled = value;
            });
          },
        ),
        _SettingsSwitchTile(
          icon: Icons.dark_mode_outlined,
          title: 'Dark Mode',
          value: _darkModeEnabled,
          onChanged: (value) {
            setState(() {
              _darkModeEnabled = value;
            });

            _showMessage(
              value
                  ? 'Dark mode enabled'
                  : 'Dark mode disabled',
            );
          },
        ),
        _SettingsTile(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          neutralIcon: true,
          onTap: () {
            _showMessage('Opening Help & Support');
          },
        ),
        _SettingsTile(
          icon: Icons.logout_rounded,
          title: 'Logout',
          destructive: true,
          showTrailing: false,
          onTap: _confirmLogout,
        ),
      ],
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String value;
  final String title;

  const _ProfileStatCard({
    required this.value,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          height: 105,
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0x80E0E8ED),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: _ProfileScreenState._primary,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _ProfileScreenState._onSurfaceVariant,
                  fontSize: 10,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
          _ProfileScreenState._outlineVariant.withValues(
            alpha: 0.35,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              18,
              13,
              18,
              11,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color(0x55DEE3E8),
                ),
              ),
            ),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: _ProfileScreenState._outline,
                fontSize: 10,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          ...List<Widget>.generate(
            children.length,
                (index) {
              return Column(
                children: [
                  children[index],
                  if (index != children.length - 1)
                    const Divider(
                      height: 1,
                      indent: 70,
                      color: Color(0x55DEE3E8),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final IconData? subtitleIcon;
  final VoidCallback onTap;
  final bool destructive;
  final bool neutralIcon;
  final bool showTrailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.subtitleIcon,
    this.destructive = false,
    this.neutralIcon = false,
    this.showTrailing = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color foregroundColor = destructive
        ? _ProfileScreenState._error
        : _ProfileScreenState._onSurface;

    final Color iconColor = destructive
        ? _ProfileScreenState._error
        : neutralIcon
        ? _ProfileScreenState._onSurfaceVariant
        : _ProfileScreenState._primary;

    final Color iconBackground = destructive
        ? _ProfileScreenState._errorContainer.withValues(alpha: 0.35)
        : neutralIcon
        ? _ProfileScreenState._surfaceContainer
        : _ProfileScreenState._primaryContainer
        .withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: foregroundColor,
                        fontSize: 14,
                        fontWeight: destructive
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          if (subtitleIcon != null) ...[
                            Icon(
                              subtitleIcon,
                              color: _ProfileScreenState._secondary,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            subtitle!,
                            style: const TextStyle(
                              color:
                              _ProfileScreenState._secondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (showTrailing)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: _ProfileScreenState._outline,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _ProfileScreenState._surfaceContainer,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: _ProfileScreenState._onSurfaceVariant,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: _ProfileScreenState._onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor:
            _ProfileScreenState._primaryContainer,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor:
            _ProfileScreenState._surfaceContainerHigh,
          ),
        ],
      ),
    );
  }
}