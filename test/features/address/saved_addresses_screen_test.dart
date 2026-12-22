import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/domain/models/saved_address.dart';
import 'package:tknowage/features/address/domain/repositories/address_repository.dart';
import 'package:tknowage/features/address/presentation/saved_addresses_screen.dart';
import 'package:tknowage/features/address/presentation/widgets/address_card.dart';
import 'package:tknowage/features/address/presentation/widgets/address_form_sheet.dart';
import 'package:tknowage/features/address/presentation/widgets/nearby_map_view.dart';
import 'package:tknowage/features/address/presentation/widgets/saved_addresses_loading_skeleton.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

class DelayedAddressRepository extends MockAddressRepository {
  final Completer<List<SavedAddress>> completer =
      Completer<List<SavedAddress>>();

  @override
  Future<List<SavedAddress>> getSavedAddresses() => completer.future;
}

class FailingAddressRepository extends MockAddressRepository {
  bool shouldSucceed = false;

  @override
  Future<List<SavedAddress>> getSavedAddresses() async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load saved addresses.');
    }
    return super.getSavedAddresses();
  }
}

class TestAddressNavigationService extends Fake
    implements AppNavigationService {
  bool didNavigateToConfirmLocation = false;
  bool didNavigateToLogin = false;
  bool didPop = false;

  @override
  void toLogin(BuildContext context, {bool clearStack = false}) {
    didNavigateToLogin = true;
  }

  @override
  Future<Map<String, String>?> toConfirmLocation(
    BuildContext context, {
    String? initialAddress,
    double? initialLatitude,
    double? initialLongitude,
    bool isPickerMode = false,
  }) {
    didNavigateToConfirmLocation = true;
    return Future.value({
      'label': 'Office',
      'address': 'Cyber City',
      'flat': 'Suite 404',
      'floor': '4th Floor',
      'landmark': 'Next to Metro',
    });
  }

  @override
  void pop<T>(BuildContext context, [T? result]) {
    didPop = true;
  }
}

Widget createSavedAddressesScreenTestApp({
  required AddressRepository repository,
}) {
  return ProviderScope(
    overrides: [
      addressRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: SavedAddressesScreen(),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
    T9AMapConfig.enableOfflineTestTiles();
  });
  tearDownAll(T9AMapConfig.reset);

  group('SavedAddressesScreen Widget Tests', () {
    testWidgets('renders loading skeleton while addresses are loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(SavedAddressesLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(const []);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SavedAddressesLoadingSkeleton), findsNothing);
      expect(find.text('Saved Addresses'), findsOneWidget);
    });

    testWidgets(
        'renders full saved addresses feed with search bar, cards, and nearby map',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Saved Addresses'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(AddressCard), findsNWidgets(3));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text("Luna's Cafe"), findsOneWidget);
      expect(find.text('NEARBY VIEW'), findsOneWidget);
      expect(find.byType(NearbyMapView), findsOneWidget);
    });

    testWidgets('filters addresses dynamically via search bar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Home');
      await tester.pump();

      expect(find.byType(AddressCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AddressCard),
          matching: find.text('Home'),
        ),
        findsOneWidget,
      );
      expect(find.text('Work'), findsNothing);

      await tester.enterText(searchField, 'NonExistentPlace');
      await tester.pump();

      expect(find.byType(AddressCard), findsNothing);
      expect(find.text('No saved addresses found'), findsOneWidget);
    });

    testWidgets('hides delete icon button while backend deletion is unsupported',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byTooltip('Delete address'), findsNothing);
      expect(find.byType(AddressCard), findsNWidgets(3));
    });

    testWidgets('redirects guest user to login when navigating to saved addresses',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockNav = TestAddressNavigationService();
      final originalService = AppNavigator.service;
      AppNavigator.service = mockNav;
      addTearDown(() => AppNavigator.service = originalService);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(_TestGuestSessionNotifier.new),
            addressRepositoryProvider.overrideWithValue(MockAddressRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: SavedAddressesScreen()),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(mockNav.didNavigateToLogin, true);
    });

    testWidgets('adds address via bottom sheet form', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final editButtons = find.byTooltip('Edit address');
      expect(editButtons, findsNWidgets(3));

      await tester.tap(editButtons.first);
      await tester.pumpAndSettle();

      expect(find.byType(AddressFormSheet), findsOneWidget);
      expect(find.text('Edit Address'), findsOneWidget);
      expect(find.text('Address Line 2 (Optional)'), findsNothing);

      final saveChangesBtn = find.text('Save Changes');
      await tester.tap(saveChangesBtn);
      await tester.pumpAndSettle();

      expect(find.text('Address updated'), findsOneWidget);
    });

    testWidgets('navigates to confirm location when add icon is tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = MockAddressRepository();
      final mockNav = TestAddressNavigationService();
      final originalService = AppNavigator.service;
      AppNavigator.service = mockNav;
      addTearDown(() => AppNavigator.service = originalService);

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final addAddressIcon = find.byTooltip('Add address');
      await tester.tap(addAddressIcon);
      await tester.pumpAndSettle();

      expect(mockNav.didNavigateToConfirmLocation, true);
      expect(find.text('Address saved successfully'), findsOneWidget);
      expect(find.byType(AddressCard), findsNWidgets(4));
    });

    testWidgets('renders error view on failure and recovers on retry',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingAddressRepository();

      await tester.pumpWidget(
        createSavedAddressesScreenTestApp(repository: failingRepo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);

      failingRepo.shouldSucceed = true;
      final retryBtn = find.text('Try Again');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('Saved Addresses'), findsOneWidget);
    });
  });
}

class _TestGuestSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => AuthSession.guest;
}
