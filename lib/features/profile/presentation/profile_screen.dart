import 'package:flutter/material.dart';

import '../../../core/constants/app_network_images.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../address/presentation/saved_addresses_screen.dart';
import '../../kyc/presentation/kyc_status_screen.dart';
import '../../rentals/presentation/rental_history_screen.dart';
import '../../wallet/presentation/wallet_payouts_screen.dart';
import 'widgets/profile_dialogs.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_settings_group.dart';
import 'widgets/profile_statistics_section.dart';
import 'widgets/setting_switch_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _profileImage = AppNetworkImages.avatarProfile;

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _openEditProfile() {
    showEditProfileSheet(
      context,
      onSave: (name, email) => _showMessage('Profile updated'),
    );
  }

  void _confirmLogout() {
    showLogoutConfirmDialog(
      context,
      onConfirm: () => _showMessage('Logout confirmed'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      leading: IconButton(
        onPressed: () {
          _showMessage('Menu clicked');
        },
        icon: Icon(Icons.menu_rounded, color: colors.onSurfaceVariant),
      ),
      actions: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.primaryContainer, width: 2),
          ),
          child: ClipOval(
            child: Image.network(
              _profileImage,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(
                  color: colors.surfaceContainer,
                  child: Icon(Icons.person_rounded, color: colors.primary),
                );
              },
            ),
          ),
        ),
      ],
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      body: Column(
        children: [
          ProfileHeaderCard(
            profileImage: _profileImage,
            name: 'Alex Rivers',
            membershipStatus: 'Premium Member',
            onEditProfile: _openEditProfile,
          ),
          const SizedBox(height: 28),
          const ProfileStatisticsSection(),
          const SizedBox(height: 24),
          ProfileSettingsSection(
            title: 'Account Settings',
            children: [
              ProfileSettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'Personal Information',
                onTap: _openEditProfile,
              ),
              ProfileSettingsTile(
                icon: Icons.how_to_reg_outlined,
                title: 'My KYC Status',
                subtitle: 'Verified',
                subtitleIcon: Icons.check_circle_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KycStatusScreen()),
                  );
                },
              ),
              ProfileSettingsTile(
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
              ProfileSettingsTile(
                icon: Icons.menu_book_outlined,
                title: 'Rental History',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RentalHistoryScreen(),
                    ),
                  );
                },
              ),
              ProfileSettingsTile(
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
          ),
          const SizedBox(height: 20),
          ProfileSettingsSection(
            title: 'Preferences',
            children: [
              SettingsSwitchTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
              SettingsSwitchTile(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                value: _darkModeEnabled,
                onChanged: (value) {
                  setState(() {
                    _darkModeEnabled = value;
                  });

                  _showMessage(
                    value ? 'Dark mode enabled' : 'Dark mode disabled',
                  );
                },
              ),
              ProfileSettingsTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                neutralIcon: true,
                onTap: () {
                  _showMessage('Opening Help & Support');
                },
              ),
              ProfileSettingsTile(
                icon: Icons.logout_rounded,
                title: 'Logout',
                destructive: true,
                showTrailing: false,
                onTap: _confirmLogout,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'T9A Book Rentals \u2022 Version 1.0.2',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.outline,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
