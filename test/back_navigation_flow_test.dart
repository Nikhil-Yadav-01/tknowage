import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/address/presentation/saved_addresses_screen.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/explore/presentation/explore_screen.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/payout_methods_screen.dart';
import 'package:tknowage/features/wallet/presentation/wallet_screen.dart';

void main() {
  setUp(() {
    RouteGuards.setAuthenticated();
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets(
      'System back button: Saved Addresses -> Profile -> Home -> exit',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext rootContext = tester.element(find.byType(MaterialApp));

    // 1. Start at Home
    AppNavigator.toHome(rootContext, clearStack: true);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // 2. Navigate to Profile tab
    final BuildContext homeContext = tester.element(find.byType(HomeScreen));
    AppNavigator.toProfile(homeContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);

    // 3. From Profile, navigate to Saved Addresses
    final BuildContext profileContext =
        tester.element(find.byType(ProfileScreen));
    AppNavigator.toSavedAddresses(profileContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SavedAddressesScreen), findsOneWidget);

    // 4. Press phone hardware back button
    // Should pop Saved Addresses and return to Profile screen
    final didPopAddress = await tester.binding.handlePopRoute();
    expect(didPopAddress, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SavedAddressesScreen), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);

    // 5. Press phone hardware back button on Profile tab
    // PopScope should intercept it and switch tab to Home screen
    final didPopProfile = await tester.binding.handlePopRoute();
    expect(didPopProfile, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // 6. Press phone hardware back button on Home tab
    // PopScope has canPop: true, so Flutter signals not handled (system exits app)
    final didPopHome = await tester.binding.handlePopRoute();
    expect(didPopHome, isFalse);
  });

  testWidgets(
      'System back button: Explore -> Book Details -> Explore -> Home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext rootContext = tester.element(find.byType(MaterialApp));

    // 1. Navigate to Explore tab
    AppNavigator.toExplore(rootContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ExploreScreen), findsOneWidget);

    // 2. Open Book Details
    final BuildContext exploreContext =
        tester.element(find.byType(ExploreScreen));
    AppNavigator.toBookDetails(
      exploreContext,
      listingId: 202,
      bookTitle: 'Atomic Habits',
      author: 'James Clear',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookDetailsScreen), findsOneWidget);

    // 3. Press hardware back button -> pops BookDetails to Explore
    final didPopBook = await tester.binding.handlePopRoute();
    expect(didPopBook, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookDetailsScreen), findsNothing);
    expect(find.byType(ExploreScreen), findsOneWidget);

    // 4. Press hardware back button -> switches Explore to Home
    final didPopExplore = await tester.binding.handlePopRoute();
    expect(didPopExplore, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets(
      'System back button: Wallet -> Payout Methods -> Wallet -> Home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext rootContext = tester.element(find.byType(MaterialApp));

    // 1. Navigate to Wallet tab
    AppNavigator.toWallet(rootContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WalletScreen), findsOneWidget);

    // 2. Open Payout Methods
    final BuildContext walletContext =
        tester.element(find.byType(WalletScreen));
    AppNavigator.toPayoutMethods(walletContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PayoutMethodsScreen), findsOneWidget);

    // 3. Press hardware back button -> pops PayoutMethods to Wallet
    final didPopPayout = await tester.binding.handlePopRoute();
    expect(didPopPayout, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PayoutMethodsScreen), findsNothing);
    expect(find.byType(WalletScreen), findsOneWidget);

    // 4. Press hardware back button -> switches Wallet to Home
    final didPopWallet = await tester.binding.handlePopRoute();
    expect(didPopWallet, isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
