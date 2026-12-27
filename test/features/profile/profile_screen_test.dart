import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/permissions/camera_permission_service.dart';
import 'package:tknowage/core/storage/app_preferences_provider.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/external_link_service.dart';
import 'package:tknowage/core/utils/share_service.dart';
import 'package:tknowage/features/books/domain/models/my_books_tab.dart';
import 'package:tknowage/features/books/presentation/providers/my_books_controller.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/domain/models/billing_profile.dart';
import 'package:tknowage/features/profile/domain/models/profile_image_upload.dart';
import 'package:tknowage/features/profile/domain/models/referral_summary.dart';
import 'package:tknowage/features/profile/domain/models/user_profile.dart';
import 'package:tknowage/features/profile/domain/repositories/profile_repository.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/profile/presentation/widgets/billing_profile_sheet.dart';
import 'package:tknowage/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_loading_skeleton.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_settings_group.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_statistics_section.dart';
import 'package:tknowage/features/profile/presentation/widgets/referral_sheet.dart';
import 'package:tknowage/features/profile/presentation/widgets/setting_switch_tile.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';
import 'package:tknowage/shared/presentation/components/support_legal_sheet.dart';

class _StubProfileRepoBase implements ProfileRepository {
  @override
  Future<UserProfile> getUserProfile() async => MockProfileRepository.defaultProfile;

  @override
  Future<String?> updateProfile({
    required String name,
    required String email,
    ProfileImageUpload? imageUpload,
    bool removeProfileImage = false,
  }) async => null;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {}

  @override
  Future<ReferralSummary> getMyReferrals() async =>
      const ReferralSummary(referralCode: 'TEST100');

  @override
  Future<BillingProfile> getBillingProfile() async => const BillingProfile();

  @override
  Future<void> updateBillingProfile(BillingProfile profile) async {}

  @override
  Future<List<GstStateOption>> getGstStates() async => const [];

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {}

  @override
  Future<void> logout() async {}
}

class DelayedProfileRepository extends _StubProfileRepoBase {
  final Completer<UserProfile> completer = Completer<UserProfile>();

  @override
  Future<UserProfile> getUserProfile() => completer.future;
}

class _TestProfileNavigationService extends Fake
    implements AppNavigationService {
  int toMyBooksCalls = 0;
  int toRentalHistoryCalls = 0;
  int toWalletCalls = 0;
  int toBookCartCalls = 0;
  int toMyOrdersCalls = 0;

  @override
  void toRentalHistory(BuildContext context) {
    toRentalHistoryCalls++;
  }

  @override
  void toMyOrders(BuildContext context, {bool replace = false}) {
    toMyOrdersCalls++;
  }

  @override
  void toMyBooks(BuildContext context) {
    toMyBooksCalls++;
  }

  @override
  void toWallet(BuildContext context) {
    toWalletCalls++;
  }

  @override
  void toBookCart(
    BuildContext context, {
    required String bookTitle,
    required double price,
    bool isRental = false,
  }) {
    toBookCartCalls++;
  }
}

class FailingProfileRepository extends _StubProfileRepoBase {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<UserProfile> getUserProfile() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Connection lost');
    }
    return MockProfileRepository().getUserProfile();
  }
}

Widget createProfileScreenTestApp({
  required ProfileRepository repository,
  ExternalLinkService? externalLinkService,
  ShareService? shareService,
}) {
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(repository),
      if (externalLinkService != null)
        externalLinkServiceProvider.overrideWithValue(externalLinkService),
      if (shareService != null)
        shareServiceProvider.overrideWithValue(shareService),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const ProfileScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('ProfileScreen Widget Tests', () {
    setUp(LocalStorage.reset);
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedProfileRepository();

      await tester.pumpWidget(
        createProfileScreenTestApp(repository: delayedRepo),
      );

      await tester.pump();
      expect(find.byType(ProfileLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const UserProfile(
          id: '',
          name: '',
          email: '',
          profileImageUrl: '',
          membershipStatus: '',
          kycStatus: '',
          booksRented: 0,
          booksListed: 0,
          totalSaved: 0,
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full profile content on data arrival', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createProfileScreenTestApp(repository: MockProfileRepository()),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ProfileHeaderCard), findsOneWidget);
      expect(find.byType(ProfileStatisticsSection), findsOneWidget);
      expect(find.byType(ProfileSettingsSection), findsNWidgets(2));
      expect(find.text('Alex Rivers'), findsOneWidget);
      expect(find.text('Premium Member'), findsOneWidget);
      expect(find.text('Personal Information'), findsOneWidget);
      expect(find.text('My KYC Status'), findsOneWidget);
    });

    testWidgets('toggling dark mode switch updates UI state', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createProfileScreenTestApp(repository: MockProfileRepository()),
      );

      await tester.pumpAndSettle();

      // Find Dark Mode switch tile
      final darkModeFinder = find.widgetWithText(SettingsSwitchTile, 'Dark Mode');
      expect(darkModeFinder, findsOneWidget);

      final switchFinder = find.descendant(
        of: darkModeFinder,
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(switchFinder);
      await tester.pumpAndSettle();

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      final updatedSwitch = tester.widget<Switch>(switchFinder);
      expect(updatedSwitch.value, true);
      expect(LocalStorage.darkModeEnabled, true);
      final element = tester.element(find.byType(ProfileScreen));
      expect(
        ProviderScope.containerOf(element)
            .read(appPreferencesProvider)
            .darkModeEnabled,
        true,
      );
    });

    testWidgets('renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingProfileRepository();

      await tester.pumpWidget(
        createProfileScreenTestApp(repository: failingRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(ProfileHeaderCard), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets('renders empty view when user profile is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createProfileScreenTestApp(
          repository: MockProfileRepository(returnEmpty: true),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('tapping statistics cards navigates to MyBooks tabs and Wallet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestProfileNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileRepositoryProvider.overrideWithValue(
              MockProfileRepository(),
            ),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              container = ProviderScope.containerOf(context);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                home: const ProfileScreen(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Books Rented'));
      await tester.pump();
      expect(testNav.toRentalHistoryCalls, 1);
      expect(testNav.toMyBooksCalls, 0);

      await tester.tap(find.text('Books Listed'));
      await tester.pump();
      expect(testNav.toMyBooksCalls, 1);
      expect(container.read(myBooksSelectedTabProvider), MyBooksTab.listed);

      await tester.tap(find.text('Earned'));
      await tester.pump();
      expect(testNav.toWalletCalls, 1);

      final cartTile = find.text('My Cart');
      await tester.ensureVisible(cartTile);
      await tester.tap(cartTile);
      await tester.pump();
      expect(testNav.toBookCartCalls, 1);
    });

    testWidgets('hides PRO badge for Free tier and shows PRO badge for paid tier',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createProfileScreenTestApp(
          repository: _StaticProfileRepository(
            const UserProfile(
              id: 'u_free',
              name: 'Nikhil',
              email: 'nikhil@example.com',
              profileImageUrl: '',
              membershipStatus: 'Free',
              kycStatus: 'Pending Admin Approval',
              booksRented: 0,
              booksListed: 0,
              totalSaved: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Free'), findsOneWidget);
      expect(find.text('PRO'), findsNothing);

      await tester.pumpWidget(
        createProfileScreenTestApp(
          repository: _StaticProfileRepository(
            const UserProfile(
              id: 'u_gold',
              name: 'Nikhil',
              email: 'nikhil@example.com',
              profileImageUrl: '',
              membershipStatus: 'Gold',
              kycStatus: 'Verified & Approved',
              booksRented: 2,
              booksListed: 1,
              totalSaved: 500,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gold'), findsOneWidget);
      expect(find.text('PRO'), findsOneWidget);
    });

    testWidgets(
        'hides About & Legal section on screen and opens legal links via Help & Support sheet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyLinks = _SpyExternalLinkService();
      await tester.pumpWidget(
        createProfileScreenTestApp(
          repository: MockProfileRepository(),
          externalLinkService: spyLinks,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ABOUT & LEGAL'), findsNothing);

      final helpTile = find.text('Help & Support');
      await tester.ensureVisible(helpTile);
      await tester.pumpAndSettle();
      await tester.tap(helpTile);
      await tester.pumpAndSettle();

      expect(find.byType(SupportLegalSheet), findsOneWidget);
      expect(find.text(AppLinks.helplineDisplay), findsOneWidget);
      expect(find.text(AppLinks.supportEmail), findsOneWidget);

      await tester.tap(find.text('About TKNOWAGE'));
      await tester.pump();
      await tester.tap(find.text('Contact Us'));
      await tester.pump();
      await tester.tap(find.text('Privacy Policy'));
      await tester.pump();
      await tester.tap(find.text('Terms of Service'));
      await tester.pump();

      expect(
        spyLinks.openedUrls,
        [
          AppLinks.aboutUsUrl,
          AppLinks.contactUrl,
          AppLinks.privacyPolicyUrl,
          AppLinks.termsUrl,
        ],
      );
    });

    testWidgets('Change Password and My Referrals sheets open and submit actions',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyShare = _SpyProfileShareService();
      await tester.pumpWidget(
        createProfileScreenTestApp(
          repository: MockProfileRepository(),
          shareService: spyShare,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();
      expect(find.byType(ChangePasswordSheet), findsOneWidget);

      final fields = find.descendant(
        of: find.byType(ChangePasswordSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), 'OldPass@123');
      await tester.enterText(fields.at(1), 'NewPass@123');
      await tester.enterText(fields.at(2), 'NewPass@123');
      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();
      expect(find.byType(ChangePasswordSheet), findsNothing);

      await tester.tap(find.text('My Referrals & Rewards'));
      await tester.pumpAndSettle();
      expect(find.byType(ReferralSheet), findsOneWidget);
      expect(find.text('ALEX100'), findsOneWidget);

      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(spyShare.sharedTexts.single, contains('ALEX100'));
    });

    testWidgets('Business & GST Billing visibility is gated to Admin only and saves updates',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Reader, Lister, Vendor, and Cafes must NOT see the Admin-only GST billing tile
      for (final role in const [(1, 'Reader'), (2, 'Lister'), (4, 'Vendor'), (5, 'Cafes')]) {
        final nonAdminRepo = _StaticProfileRepository(
          MockProfileRepository.defaultProfile.copyWith(
            roleId: role.$1,
            roleName: role.$2,
          ),
        );
        await tester.pumpWidget(
          createProfileScreenTestApp(repository: nonAdminRepo),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Business & GST Billing'),
          findsNothing,
          reason: 'Role ${role.$2} (${role.$1}) gets 403 on /api/Gst/*',
        );
      }

      final adminRepo = _StaticProfileRepository(
        MockProfileRepository.defaultProfile.copyWith(roleId: 3, roleName: 'Admin'),
      );
      await tester.pumpWidget(createProfileScreenTestApp(repository: adminRepo));
      await tester.pumpAndSettle();
      expect(find.text('Business & GST Billing'), findsOneWidget);

      await tester.tap(find.text('Business & GST Billing'));
      await tester.pumpAndSettle();
      expect(find.byType(BillingProfileSheet), findsOneWidget);

      await tester.tap(find.text('Save Billing Profile'));
      await tester.pumpAndSettle();
      expect(adminRepo.savedBilling?.businessName, 'Vendor Books');
    });

    testWidgets('EditProfileSheet supports gallery image pick, preview, removal, and save',
        (tester) async {
      ProfileImageUpload? capturedUpload;
      bool? capturedRemove;

      final pngBytes = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showEditProfileSheet(
                  context,
                  initialName: 'Nikhil',
                  initialEmail: 'nikhil@example.com',
                  initialProfileImageUrl: '',
                  pickImageOverride: () async => ProfileImageUpload(
                    bytes: pngBytes,
                    fileName: 'avatar.png',
                  ),
                  onSave: (
                    name,
                    email, {
                    imageUpload,
                    removeProfileImage = false,
                  }) async {
                    capturedUpload = imageUpload;
                    capturedRemove = removeProfileImage;
                  },
                ),
                child: const Text('Open Edit'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Edit'));
      await tester.pumpAndSettle();

      expect(find.text('Take Photo'), findsOneWidget);
      expect(find.text('From Gallery'), findsOneWidget);
      await tester.tap(find.text('From Gallery'));
      await tester.pumpAndSettle();

      expect(find.text('Remove'), findsOneWidget);

      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(capturedUpload?.fileName, 'avatar.png');
      expect(capturedRemove, isFalse);

      await tester.tap(find.text('Open Edit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('From Gallery'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pump();
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(capturedUpload, isNull);
      expect(capturedRemove, isTrue);
    });

    testWidgets(
      'EditProfileSheet Take Photo checks camera permission, captures photo, and handles denial',
      (tester) async {
        ProfileImageUpload? capturedUpload;
        final pngBytes = Uint8List.fromList([
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
          0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
          0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
          0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
          0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
          0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
          0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
          0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
          0x42, 0x60, 0x82,
        ]);

        final deniedPermission = _FakeProfileCameraPermissionService(
          initialStatus: CameraPermissionStatus.denied,
          requestedStatus: CameraPermissionStatus.denied,
        );
        int cameraCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showEditProfileSheet(
                        context,
                        initialName: 'Nikhil',
                        initialEmail: 'nikhil@example.com',
                        cameraPermissionService: deniedPermission,
                        pickCameraImageOverride: () async {
                          cameraCalls++;
                          return ProfileImageUpload(
                            bytes: pngBytes,
                            fileName: 'selfie.jpg',
                          );
                        },
                        onSave: (
                          name,
                          email, {
                          imageUpload,
                          removeProfileImage = false,
                        }) async {},
                      ),
                      child: const Text('Open Denied Camera'),
                    ),
                    ElevatedButton(
                      onPressed: () => showEditProfileSheet(
                        context,
                        initialName: 'Nikhil',
                        initialEmail: 'nikhil@example.com',
                        cameraPermissionService:
                            const _FakeProfileCameraPermissionService(
                          initialStatus: CameraPermissionStatus.granted,
                        ),
                        pickCameraImageOverride: () async => ProfileImageUpload(
                          bytes: pngBytes,
                          fileName: 'camera_selfie.jpg',
                        ),
                        onSave: (
                          name,
                          email, {
                          imageUpload,
                          removeProfileImage = false,
                        }) async {
                          capturedUpload = imageUpload;
                        },
                      ),
                      child: const Text('Open Granted Camera'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Denied Camera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take Photo'));
        await tester.pumpAndSettle();
        expect(cameraCalls, 0);
        expect(
          find.text('Camera permission is required to take a profile photo.'),
          findsOneWidget,
        );
        Navigator.of(tester.element(find.text('Save Changes'))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Granted Camera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take Photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();
        expect(capturedUpload?.fileName, 'camera_selfie.jpg');
      },
    );

    testWidgets('dark theme separates neutral and status subtitles cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final perksSubtitle = tester.widget<Text>(
        find.text('View plans & active benefits'),
      );
      final kycSubtitle = tester.widget<Text>(find.text('Verified'));

      expect(
        perksSubtitle.style?.color,
        AppTheme.darkTheme.colorScheme.onSurfaceVariant,
      );
      expect(
        kycSubtitle.style?.color,
        AppTheme.darkTheme.colorScheme.primary,
      );
    });

    testWidgets('tapping My Orders tile navigates via AppNavigator.toMyOrders',
        (tester) async {
      final previous = AppNavigator.service;
      final spyNav = _TestProfileNavigationService();
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = previous);

      await tester.pumpWidget(
        createProfileScreenTestApp(repository: MockProfileRepository()),
      );
      await tester.pumpAndSettle();

      final myOrdersFinder = find.text('My Orders');
      await tester.ensureVisible(myOrdersFinder);
      await tester.tap(myOrdersFinder);
      await tester.pump();

      expect(spyNav.toMyOrdersCalls, 1);
    });
  });
}

class _SpyProfileShareService implements ShareService {
  final List<String> sharedTexts = <String>[];

  @override
  Future<ShareOutcome> shareText({required String text, String? subject}) async {
    sharedTexts.add(text);
    return ShareOutcome.shared;
  }
}

class _SpyExternalLinkService implements ExternalLinkService {
  final List<String> openedUrls = <String>[];

  @override
  Future<bool> callHelpline() async => true;

  @override
  Future<bool> emailSupport({String? subject}) async => true;

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }
}

class _StaticProfileRepository extends _StubProfileRepoBase {
  final UserProfile _profile;
  BillingProfile? savedBilling;

  _StaticProfileRepository(this._profile);

  @override
  Future<UserProfile> getUserProfile() async => _profile;

  @override
  Future<BillingProfile> getBillingProfile() async =>
      const BillingProfile(businessName: 'Vendor Books');

  @override
  Future<void> updateBillingProfile(BillingProfile profile) async {
    savedBilling = profile;
  }
}

class _FakeProfileCameraPermissionService implements CameraPermissionService {
  final CameraPermissionStatus initialStatus;
  final CameraPermissionStatus? requestedStatus;

  const _FakeProfileCameraPermissionService({
    required this.initialStatus,
    this.requestedStatus,
  });

  @override
  Future<CameraPermissionStatus> checkStatus() async => initialStatus;

  @override
  Future<CameraPermissionStatus> requestPermission() async =>
      requestedStatus ?? initialStatus;

  @override
  Future<bool> openAppSettings() async => true;
}
