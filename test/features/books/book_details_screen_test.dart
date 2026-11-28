import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/data/repositories/book_details_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';
import 'package:tknowage/features/books/domain/models/book_details.dart';
import 'package:tknowage/features/books/domain/repositories/book_details_repository.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/book_details_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';

class LoadingBookDetailsRepository implements BookDetailsRepository {
  final Completer<BookDetails> completer;
  LoadingBookDetailsRepository(this.completer);

  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) =>
      completer.future;

  @override
  Future<BookDetails> toggleFavorite(String bookId) async =>
      MockBookDetailsRepository.defaultBook;

  @override
  Future<void> addToCart(String bookId, {required bool isRental}) async {}
}

class RecoverableBookDetailsRepository implements BookDetailsRepository {
  bool shouldThrow = true;

  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    if (shouldThrow) {
      throw const ServerFailure('Connection failed');
    }
    return MockBookDetailsRepository.defaultBook;
  }

  @override
  Future<BookDetails> toggleFavorite(String bookId) async =>
      MockBookDetailsRepository.defaultBook;

  @override
  Future<void> addToCart(String bookId, {required bool isRental}) async {}
}

void main() {
  Widget buildTestableScreen({
    BookDetailsRepository? repository,
  }) {
    return ProviderScope(
      overrides: [
        bookDetailsRepositoryProvider.overrideWithValue(
          repository ?? MockBookDetailsRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const BookDetailsScreen(
          listingId: 101,
          bookTitle: 'Atomic Habits',
          author: 'James Clear',
          buyPrice: 349,
          rentPrice: 15,
        ),
      ),
    );
  }

  group('BookDetailsScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<BookDetails>();
      final loadingRepo = LoadingBookDetailsRepository(completer);

      await tester.pumpWidget(buildTestableScreen(repository: loadingRepo));
      await tester.pump();

      expect(find.byType(BookDetailsLoadingSkeleton), findsOneWidget);

      completer.complete(MockBookDetailsRepository.defaultBook);
      await tester.pumpAndSettle();
    });

    testWidgets('renders full book details content on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('James Clear'), findsOneWidget);
      expect(find.text('About the Book'), findsOneWidget);
      expect(find.text('Reader Reviews'), findsOneWidget);
      expect(find.text('Available Nearby'), findsOneWidget);
      expect(find.text('Blue Tokai'), findsOneWidget);
      expect(find.text('Third Wave Coffee'), findsOneWidget);
    });

    testWidgets('renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = RecoverableBookDetailsRepository();

      await tester.pumpWidget(buildTestableScreen(repository: repo));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Try Again'), findsOneWidget);

      repo.shouldThrow = false;
      await tester.tap(find.text('Try Again'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Atomic Habits'), findsOneWidget);
    });

    testWidgets('renders empty view when book details is empty',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockBookDetailsRepository(returnEmpty: true);

      await tester.pumpWidget(buildTestableScreen(repository: emptyRepo));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets(
        'guest tapping Add to Cart redirects without mutating cart or showing added snackbar',
        (tester) async {
      RouteGuards.setGuest();
      final previousService = AppNavigator.service;
      final testNav = _TestBookDetailsNavService();
      AppNavigator.service = testNav;
      addTearDown(() {
        AppNavigator.service = previousService;
        RouteGuards.reset();
      });

      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _TrackingBookDetailsRepository();
      await tester.pumpWidget(buildTestableScreen(repository: repo));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('ADD'));
      await tester.pump();

      expect(repo.addToCartCalled, isFalse);
      expect(find.textContaining('to cart'), findsNothing);
      expect(testNav.bookCartCalled, isTrue);
    });
  });
}

class _TrackingBookDetailsRepository extends MockBookDetailsRepository {
  bool addToCartCalled = false;

  @override
  Future<void> addToCart(String bookId, {required bool isRental}) async {
    addToCartCalled = true;
  }
}

class _TestBookDetailsNavService extends Fake implements AppNavigationService {
  bool bookCartCalled = false;

  @override
  void toBookCart(
    BuildContext context, {
    required String bookTitle,
    required double price,
    bool isRental = false,
  }) {
    bookCartCalled = true;
  }
}

