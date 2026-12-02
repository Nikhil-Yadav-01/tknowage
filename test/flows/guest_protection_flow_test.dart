import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/books/data/repositories/book_details_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';
import 'package:tknowage/features/books/presentation/book_cart_screen.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/explore/data/repositories/explore_repository_provider.dart';
import 'package:tknowage/features/explore/data/repositories/mock_explore_repository.dart';
import 'package:tknowage/features/explore/presentation/explore_screen.dart';
import 'package:tknowage/features/explore/presentation/search_results_screen.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/wallet/presentation/wallet_screen.dart';

void main() {
  setUp(() {
    RouteGuards.setGuest();
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets('E2E Guest Access Control: Public routes are accessible without auth',
      (WidgetTester tester) async {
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
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext context = tester.element(find.byType(MaterialApp));

    // 1. Guest can access /home
    AppNavigator.toHome(context);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // 2. Guest can access /explore
    final homeContext = tester.element(find.byType(HomeScreen));
    AppNavigator.toExplore(homeContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ExploreScreen), findsOneWidget);

    // 3. Guest can access /books/details
    final exploreContext = tester.element(find.byType(ExploreScreen));
    AppNavigator.toBookDetails(
      exploreContext,
      listingId: 202,
      bookTitle: 'Atomic Habits',
      author: 'James Clear',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookDetailsScreen), findsOneWidget);

    // 4. Guest can access /explore/search
    final bookContext = tester.element(find.byType(BookDetailsScreen));
    AppNavigator.toSearchResults(bookContext, initialQuery: 'Flutter');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(SearchResultsScreen), findsOneWidget);
  });

  testWidgets(
      'E2E Guest Protection: Protected routes (profile, wallet, cart) redirect to LoginScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: T9AApp()));
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext context = tester.element(find.byType(MaterialApp));

    // 1. Guest attempting to visit /profile is redirected to Login
    AppNavigator.toProfile(context);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // 2. Guest attempting to visit /wallet is redirected to Login
    final loginContext = tester.element(find.byType(LoginScreen));
    AppNavigator.toWallet(loginContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WalletScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // 3. Guest attempting to visit /books/cart is redirected to Login
    AppNavigator.toBookCart(
      loginContext,
      bookTitle: 'Deep Work',
      price: 299,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookCartScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
