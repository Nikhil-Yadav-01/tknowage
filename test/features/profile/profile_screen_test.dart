import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/domain/models/user_profile.dart';
import 'package:tknowage/features/profile/domain/repositories/profile_repository.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_loading_skeleton.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_settings_group.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_statistics_section.dart';
import 'package:tknowage/features/profile/presentation/widgets/setting_switch_tile.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedProfileRepository implements ProfileRepository {
  final Completer<UserProfile> completer = Completer<UserProfile>();

  @override
  Future<UserProfile> getUserProfile() => completer.future;

  @override
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {}

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {}

  @override
  Future<void> logout() async {}
}

class FailingProfileRepository implements ProfileRepository {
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

  @override
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {}

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {}

  @override
  Future<void> logout() async {}
}

Widget createProfileScreenTestApp({
  required ProfileRepository repository,
}) {
  return ProviderScope(
    overrides: [
      profileRepositoryProvider.overrideWithValue(repository),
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
  });
}
