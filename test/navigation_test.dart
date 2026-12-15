import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/app_router.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/presentation/explore_screen.dart';
import 'package:tknowage/features/explore/presentation/search_results_screen.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/wallet_screen.dart';
import 'package:tknowage/features/address/presentation/confirm_location_screen.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

void main() {
  setUpAll(T9AMapConfig.enableOfflineTestTiles);
  tearDownAll(T9AMapConfig.reset);

  setUp(() {
    RouteGuards.setAuthenticated();
  });

  tearDown(() {
    RouteGuards.reset();
  });
  testWidgets('Navigation to BookDetails and ConfirmLocation test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext context = tester.element(find.byType(MaterialApp));

    // Navigate to Home
    AppNavigator.toHome(context, clearStack: true);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Now navigate to Book Details
    final BuildContext homeContext = tester.element(find.byType(MaterialApp));
    AppNavigator.toBookDetails(
      homeContext,
      listingId: 101,
      bookTitle: 'Test Book',
      author: 'Test Author',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Expect BookDetailsScreen to be displayed with ID-only URL query
    expect(find.byType(BookDetailsScreen), findsOneWidget);
    final bookUri = AppRouter.router.routeInformationProvider.value.uri;
    expect(bookUri.path, '/books/details');
    expect(bookUri.queryParameters, {'id': '101'});

    // Pop back
    final BuildContext bookContext = tester.element(find.byType(BookDetailsScreen));
    AppNavigator.pop(bookContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Now test Confirm Location
    final BuildContext currentContext = tester.element(find.byType(MaterialApp));
    AppNavigator.toConfirmLocation(currentContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Expect ConfirmLocationScreen to be displayed
    expect(find.byType(ConfirmLocationScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Bottom bar tab and search results navigation test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeRepositoryProvider.overrideWithValue(
            MockHomeRepository(latency: Duration.zero),
          ),
          exploreRepositoryProvider.overrideWithValue(
            const MockExploreRepository(),
          ),
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext context = tester.element(find.byType(MaterialApp));

    // Navigate to Explore tab
    AppNavigator.toExplore(context);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ExploreScreen), findsOneWidget);

    // Navigate to Wallet tab
    final BuildContext exploreContext = tester.element(find.byType(MaterialApp));
    AppNavigator.toWallet(exploreContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WalletScreen), findsOneWidget);

    // Navigate to Search Results with query
    final BuildContext walletContext = tester.element(find.byType(MaterialApp));
    AppNavigator.toSearchResults(walletContext, initialQuery: 'Clean Code');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SearchResultsScreen), findsOneWidget);

    // Pop back to Wallet
    final BuildContext searchContext = tester.element(find.byType(SearchResultsScreen));
    AppNavigator.maybePop(searchContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WalletScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
