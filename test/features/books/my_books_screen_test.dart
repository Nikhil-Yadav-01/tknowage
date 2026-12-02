import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/data/dto/book_dtos.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';
import 'package:tknowage/features/books/data/repositories/my_books_repository_provider.dart';
import 'package:tknowage/features/books/domain/models/active_book.dart';
import 'package:tknowage/features/books/domain/models/history_book.dart';
import 'package:tknowage/features/books/domain/models/listed_book.dart';
import 'package:tknowage/features/books/domain/models/my_books_feed_data.dart';
import 'package:tknowage/features/books/domain/models/purchased_book.dart';
import 'package:tknowage/features/books/domain/models/wishlist_book.dart';
import 'package:tknowage/features/books/domain/repositories/my_books_repository.dart';
import 'package:tknowage/features/books/presentation/my_books_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_active_tab.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_listed_tab.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_loading_skeleton.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_summary_card.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_tab_bar.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_wishlist_tab.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedMyBooksRepository implements MyBooksRepository {
  final Completer<MyBooksFeedData> completer = Completer<MyBooksFeedData>();

  @override
  Future<MyBooksFeedData> getMyBooksFeed() => completer.future;

  @override
  Future<List<ActiveBook>> getActiveBooks() async => [];

  @override
  Future<List<ListedBook>> getListedBooks() async => [];

  @override
  Future<List<PurchasedBook>> getPurchasedBooks() async => [];

  @override
  Future<List<HistoryBook>> getHistoryBooks() async => [];

  @override
  Future<List<WishlistBook>> getWishlistBooks() async => [];

  @override
  Future<void> removeFromWishlist(WishlistBook book) async {}

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {}

  @override
  Future<void> removeListing(ListedBook book) async {}

  @override
  Future<void> addListing(AddBookRequestDto request) async {}

  @override
  Future<List<String>> getBookCategories() async => const ['Fiction'];
}

class FailingMyBooksRepository implements MyBooksRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<MyBooksFeedData> getMyBooksFeed() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Connection lost');
    }
    return MockMyBooksRepository().getMyBooksFeed();
  }

  @override
  Future<List<ActiveBook>> getActiveBooks() async => [];

  @override
  Future<List<ListedBook>> getListedBooks() async => [];

  @override
  Future<List<PurchasedBook>> getPurchasedBooks() async => [];

  @override
  Future<List<HistoryBook>> getHistoryBooks() async => [];

  @override
  Future<List<WishlistBook>> getWishlistBooks() async => [];

  @override
  Future<void> removeFromWishlist(WishlistBook book) async {}

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {}

  @override
  Future<void> removeListing(ListedBook book) async {}

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    throw const SocketException('Connection lost');
  }

  @override
  Future<List<String>> getBookCategories() async => const ['Fiction'];
}

Widget createMyBooksScreenTestApp({
  required MyBooksRepository repository,
}) {
  return ProviderScope(
    overrides: [
      myBooksRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const MyBooksScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('MyBooksScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedMyBooksRepository();

      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: delayedRepo),
      );

      await tester.pump();
      expect(find.byType(MyBooksLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [],
          purchasedBooks: [],
          historyBooks: [],
          wishlistBooks: [],
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full my books feed on data arrival', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: MockMyBooksRepository()),
      );

      await tester.pumpAndSettle();

      expect(find.byType(MyBooksSummaryCard), findsOneWidget);
      expect(find.byType(MyBooksTabBar), findsOneWidget);
      expect(find.byType(MyBooksActiveTab), findsOneWidget);
      expect(find.text('The Quiet Mind'), findsOneWidget);
    });

    testWidgets('switching to Listed tab renders ListedTab and FAB', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: MockMyBooksRepository()),
      );

      await tester.pumpAndSettle();

      // Tap Listed tab pill
      await tester.tap(find.text('Listed'));
      await tester.pumpAndSettle();

      expect(find.byType(MyBooksListedTab), findsOneWidget);
      expect(find.text('List a Book'), findsOneWidget);
    });

    testWidgets('switching to Wishlist tab renders WishlistTab', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: MockMyBooksRepository()),
      );

      await tester.pumpAndSettle();

      // Tap Wishlist tab pill
      await tester.tap(find.text('Wishlist'));
      await tester.pumpAndSettle();

      expect(find.byType(MyBooksWishlistTab), findsOneWidget);
    });

    testWidgets('renders error view on failure, and recovers when retry tapped', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingMyBooksRepository();

      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: failingRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(MyBooksActiveTab), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets('renders empty view when feed is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createMyBooksScreenTestApp(
          repository: MockMyBooksRepository(returnEmpty: true),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('Explore Books'), findsOneWidget);
      expect(find.text('List a Book'), findsOneWidget);
    });
  });
}
