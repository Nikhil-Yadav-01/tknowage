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
import 'package:tknowage/features/address/domain/repositories/address_repository.dart';
import 'package:tknowage/features/address/presentation/confirm_location_screen.dart';
import 'package:tknowage/features/address/presentation/widgets/address_form_field.dart';
import 'package:tknowage/features/address/presentation/widgets/confirm_location_header.dart';
import 'package:tknowage/features/address/presentation/widgets/confirm_location_loading_skeleton.dart';
import 'package:tknowage/features/address/presentation/widgets/confirm_location_map.dart';
import 'package:tknowage/features/address/presentation/widgets/location_search_bar.dart';
import 'package:tknowage/features/address/presentation/widgets/save_address_button.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

class DelayedAddressRepository extends MockAddressRepository {
  final Completer<String> completer = Completer<String>();

  @override
  Future<String> reverseGeocodeLocation({
    double? latitude,
    double? longitude,
  }) =>
      completer.future;
}

class FailingAddressRepository extends MockAddressRepository {
  bool shouldSucceed = false;

  @override
  Future<String> reverseGeocodeLocation({
    double? latitude,
    double? longitude,
  }) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not detect location coordinates.');
    }
    return super.reverseGeocodeLocation(
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class TestAddressNavigationService extends Fake
    implements AppNavigationService {
  bool didMaybePop = false;
  dynamic poppedResult;

  @override
  void maybePop(BuildContext context) {
    didMaybePop = true;
  }

  @override
  void pop<T extends Object?>(BuildContext context, [T? result]) {
    poppedResult = result;
  }
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
    T9AMapConfig.enableOfflineTestTiles();
  });
  tearDownAll(T9AMapConfig.reset);

  Widget buildTestWidget({
    required AddressRepository repository,
    String? initialAddress,
  }) {
    return ProviderScope(
      overrides: [
        addressRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: ConfirmLocationScreen(initialAddress: initialAddress),
      ),
    );
  }

  group('ConfirmLocationScreen Widget Tests', () {
    testWidgets('renders loading skeleton while controller future is pending',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedAddressRepository();

      await tester.pumpWidget(
        buildTestWidget(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(ConfirmLocationLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete('452 East 57th Street, Manhattan, NY');
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ConfirmLocationLoadingSkeleton), findsNothing);
      expect(find.byType(ConfirmLocationMap), findsOneWidget);
    });

    testWidgets('renders full confirm location layout with initial address',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockAddressRepository();

      await tester.pumpWidget(
        buildTestWidget(
          repository: repo,
          initialAddress: '10 Downing Street, London',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ConfirmLocationMap), findsOneWidget);
      expect(find.byType(LocationSearchBar), findsOneWidget);
      expect(find.byType(ConfirmLocationHeader), findsOneWidget);
      expect(find.text('10 Downing Street, London'), findsOneWidget);
      expect(find.text('SAVE AS'), findsNothing);
      expect(find.text('Set as default address'), findsOneWidget);
      expect(find.byType(SaveAddressButton), findsOneWidget);
    });

    testWidgets('search bar submission updates address header',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockAddressRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final searchField = find.descendant(
        of: find.byType(LocationSearchBar),
        matching: find.byType(TextField),
      );
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'Baker Street 221B');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(ConfirmLocationHeader),
          matching: find.text('Baker Street 221B'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('toggling Set as default address updates saved payload',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prevNav = AppNavigator.service;
      final testNav = TestAddressNavigationService();
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockAddressRepository();

      await tester.pumpWidget(
        buildTestWidget(repository: repo, initialAddress: '100 Main St'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final flatField = find.descendant(
        of: find.widgetWithText(AddressFormField, 'Flat / Building'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(flatField, 'Flat 9B');
      await tester.tap(find.text('Set as default address'));
      await tester.pump();

      await tester.tap(find.byType(SaveAddressButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final payload = testNav.poppedResult as Map<String, String>;
      expect(payload['isDefault'], 'true');
    });

    testWidgets('layer button toggles satellite view and shows snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockAddressRepository();

      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final layerBtn = find.byIcon(Icons.layers_outlined);
      expect(layerBtn, findsOneWidget);

      await tester.tap(layerBtn);
      await tester.pump();

      expect(find.textContaining('Satellite'), findsOneWidget);
    });

    testWidgets(
        'form field entry and save address button pops result through AppNavigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prevNav = AppNavigator.service;
      final testNav = TestAddressNavigationService();
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockAddressRepository();

      await tester.pumpWidget(
        buildTestWidget(
          repository: repo,
          initialAddress: '742 Evergreen Terrace',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Attempt save with empty flat field -> form validator blocks pop
      final saveBtn = find.byType(SaveAddressButton);
      expect(saveBtn, findsOneWidget);

      await tester.tap(saveBtn);
      await tester.pump();

      expect(find.text('Required'), findsOneWidget);
      expect(testNav.poppedResult, isNull);

      // Fill in Flat field
      final flatField = find.descendant(
        of: find.widgetWithText(AddressFormField, 'Flat / Building'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(flatField, 'Apt 12');
      await tester.pump();

      // Tap save address again
      await tester.tap(saveBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.poppedResult, isNotNull);
      final payload = testNav.poppedResult as Map<String, String>;
      expect(payload['flat'], 'Apt 12');
      expect(payload['address'], '742 Evergreen Terrace');
      expect(payload['label'], 'Home');
    });

    testWidgets('renders error view on failure and recovers on retry',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingAddressRepository();

      await tester.pumpWidget(
        buildTestWidget(repository: failingRepo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);

      failingRepo.shouldSucceed = true;

      final retryBtn = find.text('Try Again');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);

      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(ConfirmLocationMap), findsOneWidget);
      expect(find.byType(T9AMapView), findsOneWidget);
    });

    testWidgets('map pin movement and entered city/postal details save in payload',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prevNav = AppNavigator.service;
      final testNav = TestAddressNavigationService();
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final repo = MockAddressRepository();
      await tester.pumpWidget(buildTestWidget(repository: repo));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final mapWidget = tester.widget<ConfirmLocationMap>(
        find.byType(ConfirmLocationMap),
      );
      mapWidget.onCenterChanged?.call(26.8467, 80.9462);
      await tester.pumpAndSettle();

      final flatField = find.descendant(
        of: find.widgetWithText(AddressFormField, 'Flat / Building'),
        matching: find.byType(TextFormField),
      );
      final cityField = find.descendant(
        of: find.widgetWithText(AddressFormField, 'City'),
        matching: find.byType(TextFormField),
      );
      final postalField = find.descendant(
        of: find.widgetWithText(AddressFormField, 'Postal Code'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(flatField, 'Plot 42');
      await tester.enterText(cityField, 'Lucknow');
      await tester.enterText(postalField, '226001');
      await tester.pump();

      await tester.tap(find.byType(SaveAddressButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final payload = testNav.poppedResult as Map<String, String>;
      expect(payload['latitude'], '26.846700');
      expect(payload['longitude'], '80.946200');
      expect(payload['flat'], 'Plot 42');
      expect(payload['city'], 'Lucknow');
      expect(payload['postalCode'], '226001');
    });

    testWidgets(
        'hides Saved Addresses title, expands map full screen, and supports picker mode with initial coords',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            addressRepositoryProvider.overrideWithValue(MockAddressRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ConfirmLocationScreen(
              initialAddress: 'Gomti Nagar, Lucknow',
              initialLatitude: 26.85,
              initialLongitude: 80.99,
              isPickerMode: true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Saved Addresses'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.add_location_alt_outlined), findsOneWidget);
      expect(find.text('Use This Location'), findsOneWidget);
      expect(find.text('Also save to my Saved Addresses'), findsOneWidget);

      final mapSize = tester.getSize(find.byType(ConfirmLocationMap));
      expect(mapSize.height, 1920);
      expect(mapSize.width, 1080);

      final mapWidget = tester.widget<ConfirmLocationMap>(
        find.byType(ConfirmLocationMap),
      );
      expect(mapWidget.latitude, closeTo(26.85, 0.001));
      expect(mapWidget.longitude, closeTo(80.99, 0.001));
    });
  });
}
