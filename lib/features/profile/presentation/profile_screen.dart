import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
// import '../../../core/utils/external_link_service.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/support_legal_sheet.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../auth/domain/models/verification_progress.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../books/domain/models/my_books_tab.dart';
import '../../books/presentation/providers/my_books_controller.dart';
import '../domain/models/user_profile.dart';
import 'providers/profile_controller.dart';
import 'widgets/profile_dialogs.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_loading_skeleton.dart';
import 'widgets/profile_settings_group.dart';
import 'widgets/profile_statistics_section.dart';
import 'widgets/setting_switch_tile.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  void _showMessage(String message) {
    context.showInfoSnackBar(message);
  }

  void _openMyBooksTab(MyBooksTab tab) {
    ref.read(myBooksSelectedTabProvider.notifier).state = tab;
    AppNavigator.toMyBooks(context);
  }

  void _openEditProfile(UserProfile user) {
    showEditProfileSheet(
      context,
      initialName: user.name,
      initialEmail: user.email,
      initialProfileImageUrl: user.profileImageUrl,
      onSave: (
        name,
        email, {
        imageUpload,
        removeProfileImage = false,
      }) async {
        try {
          await ref.read(profileControllerProvider.notifier).updateProfile(
                name: name,
                email: email,
                imageUpload: imageUpload,
                removeProfileImage: removeProfileImage,
              );
          if (!mounted) return;
          context.showSuccessSnackBar('Profile updated');
        } catch (e) {
          if (!mounted) return;
          context.showErrorSnackBar(AppFailure.from(e).message);
          rethrow;
        }
      },
    );
  }

  void _openChangePassword() {
    showChangePasswordSheet(
      context,
      onSubmit: ({
        required String currentPassword,
        required String newPassword,
        required String confirmPassword,
      }) async {
        await ref.read(profileControllerProvider.notifier).changePassword(
              currentPassword: currentPassword,
              newPassword: newPassword,
              confirmPassword: confirmPassword,
            );
      },
    );
  }

  void _confirmLogout() {
    showLogoutConfirmDialog(
      context,
      onConfirm: () {
        ref.read(profileControllerProvider.notifier).logout();
        _showMessage('Logout confirmed');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final profileState = ref.watch(profileControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      showHeader: false,
      // title: 'Profile',
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      onRefresh: () => ref.read(profileControllerProvider.notifier).refresh(),
      body: AsyncStateView<UserProfile>(
        value: profileState,
        loading: const ProfileLoadingSkeleton(),
        onRetry: () => ref.read(profileControllerProvider.notifier).refresh(),
        emptyChecker: (user) => user.isEmpty,
        builder: (user) {
          return Column(
            children: [
              ProfileHeaderCard(
                profileImage: user.profileImageUrl,
                name: user.name,
                membershipStatus: user.membershipStatus,
                roleName: user.roleName,
                mobile: user.mobile,
                onEditProfile: () => _openEditProfile(user),
              ),
                  const SizedBox(height: 28),
                  ProfileStatisticsSection(
                    booksRented: '${user.booksRented}',
                    booksListed: '${user.booksListed}',
                    earned: '₹${user.totalSaved.toStringAsFixed(0)}',
                    onBooksRentedTap: () => AppNavigator.toRentalHistory(context),
                    onBooksListedTap: () => _openMyBooksTab(MyBooksTab.listed),
                    onEarnedTap: () => AppNavigator.toWallet(context),
                  ),
                  const SizedBox(height: 24),
                  ProfileSettingsSection(
                    title: 'Account Settings',
                    children: [
                      ProfileSettingsTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Personal Information',
                        onTap: () => _openEditProfile(user),
                      ),
                      ProfileSettingsTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Change Password',
                        subtitle: 'Update your login password',
                        onTap: _openChangePassword,
                      ),
                      ProfileSettingsTile(
                        icon: Icons.card_giftcard_outlined,
                        title: 'My Referrals & Rewards',
                        subtitle: user.referralCode.trim().isNotEmpty
                            ? 'Invite code: ${user.referralCode}'
                            : 'Invite friends & earn rewards',
                        onTap: () => showReferralSheet(context),
                      ),
                      if (user.isBusinessRole)
                        ProfileSettingsTile(
                          icon: Icons.receipt_long_outlined,
                          title: 'Business & GST Billing',
                          subtitle: 'Manage GSTIN, PAN & billing details',
                          onTap: () => showBillingProfileSheet(context),
                        ),
                      ProfileSettingsTile(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Membership & Reading Perks',
                        subtitle: 'View plans & active benefits',
                        onTap: () => AppNavigator.toMembershipPlans(context),
                      ),
                      Builder(
                        builder: (context) {
                          final authUser = ref.watch(authSessionProvider).user;
                          final progress = VerificationPolicy.effectiveProgress(authUser);
                          final subtitle = authUser != null
                              ? VerificationPolicy.profileStatusLabel(authUser)
                              : user.kycStatus;
                          final isFullyApproved =
                              VerificationPolicy.evaluateVerifiedActionGate(
                                    authUser,
                                  ) ==
                                  null;
                          final subtitleIcon = isFullyApproved
                              ? Icons.check_circle_rounded
                              : (progress.serverKycStatus ==
                                      ServerKycStatus.rejected
                                  ? Icons.error_outline_rounded
                                  : (progress.serverKycStatus ==
                                          ServerKycStatus.pending
                                      ? Icons.hourglass_top_rounded
                                      : Icons.verified_user_outlined));
                          return ProfileSettingsTile(
                            icon: Icons.how_to_reg_outlined,
                            title: 'My KYC Status',
                            subtitle: subtitle,
                            subtitleIcon: subtitleIcon,
                            highlightSubtitle: true,
                            onTap: () => AppNavigator.toKycStatus(context),
                          );
                        },
                      ),
                      ProfileSettingsTile(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Wallet & Payouts',
                        onTap: () => AppNavigator.toWallet(context),
                      ),
                      ProfileSettingsTile(
                        icon: Icons.shopping_cart_outlined,
                        title: 'My Cart',
                        subtitle: 'View items ready for checkout',
                        onTap: () => AppNavigator.toBookCart(
                          context,
                          bookTitle: '',
                          price: 0.0,
                        ),
                      ),
                      ProfileSettingsTile(
                        icon: Icons.receipt_long_outlined,
                        title: 'My Orders',
                        subtitle: 'Purchases, rentals & memberships',
                        onTap: () => AppNavigator.toMyOrders(context),
                      ),
                      ProfileSettingsTile(
                        icon: Icons.menu_book_outlined,
                        title: 'Rental History',
                        onTap: () => AppNavigator.toRentalHistory(context),
                      ),
                      ProfileSettingsTile(
                        icon: Icons.location_on_outlined,
                        title: 'Saved Addresses',
                        onTap: () => AppNavigator.toSavedAddresses(context),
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
                        value: user.notificationsEnabled,
                        onChanged: (value) {
                          ref.read(profileControllerProvider.notifier).toggleNotifications(value);
                        },
                      ),
                      SettingsSwitchTile(
                        icon: Icons.dark_mode_outlined,
                        title: 'Dark Mode',
                        value: user.darkModeEnabled,
                        onChanged: (value) {
                          ref.read(profileControllerProvider.notifier).toggleDarkMode(value);
                          _showMessage(
                            value ? 'Dark mode enabled' : 'Dark mode disabled',
                          );
                        },
                      ),
                      ProfileSettingsTile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support',
                        subtitle:
                            '${AppLinks.helplineDisplay} • ${AppLinks.supportEmail}',
                        neutralIcon: true,
                        onTap: () => showSupportLegalSheet(context, ref),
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
                  // Hidden for now — accessible from Preferences -> Help & Support sheet.
                  // const SizedBox(height: 20),
                  // ProfileSettingsSection(
                  //   title: 'About & Legal',
                  //   children: [
                  //     ProfileSettingsTile(
                  //       icon: Icons.info_outline_rounded,
                  //       title: 'About Us',
                  //       neutralIcon: true,
                  //       onTap: () => ref
                  //           .read(externalLinkServiceProvider)
                  //           .openUrl(AppLinks.aboutUsUrl),
                  //     ),
                  //     ProfileSettingsTile(
                  //       icon: Icons.support_agent_outlined,
                  //       title: 'Contact Us',
                  //       neutralIcon: true,
                  //       onTap: () => ref
                  //           .read(externalLinkServiceProvider)
                  //           .openUrl(AppLinks.contactUrl),
                  //     ),
                  //     ProfileSettingsTile(
                  //       icon: Icons.privacy_tip_outlined,
                  //       title: 'Privacy Policy',
                  //       neutralIcon: true,
                  //       onTap: () => ref
                  //           .read(externalLinkServiceProvider)
                  //           .openUrl(AppLinks.privacyPolicyUrl),
                  //     ),
                  //     ProfileSettingsTile(
                  //       icon: Icons.description_outlined,
                  //       title: 'Terms of Service',
                  //       neutralIcon: true,
                  //       onTap: () => ref
                  //           .read(externalLinkServiceProvider)
                  //           .openUrl(AppLinks.termsUrl),
                  //     ),
                  //   ],
                  // ),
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
              );
            },
      ),
    );
  }
}

