import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/map_launcher.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/share_service.dart';
import 'package:tknowage/features/books/data/repositories/book_details_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';
import 'package:tknowage/features/books/domain/models/book_availability_location.dart';
import 'package:tknowage/features/books/domain/models/book_details.dart';
import 'package:tknowage/features/books/domain/models/book_review.dart';
import 'package:tknowage/features/books/domain/repositories/book_details_repository.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/book_availability_section.dart';
import 'package:tknowage/features/books/presentation/widgets/book_details_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_view.dart';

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
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async =>
      MockBookDetailsRepository.defaultBook;

  @override
  Future<void> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {}

  @override
  Future<List<BookReview>> submitReview({
    required int bookId,
    required int rating,
    required String comment,
  }) async =>
      const [];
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
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async =>
      MockBookDetailsRepository.defaultBook;

  @override
  Future<void> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {}

  @override
  Future<List<BookReview>> submitReview({
    required int bookId,
    required int rating,
    required String comment,
  }) async =>
      const [];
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
    setUpAll(T9AMapConfig.enableOfflineTestTiles);
    tearDownAll(T9AMapConfig.reset);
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
      expect(find.text('Choose Your Option'), findsOneWidget);
      expect(find.text('About the Book'), findsOneWidget);
      expect(find.text('Reader Reviews'), findsOneWidget);
      expect(find.text('Availability & Location'), findsOneWidget);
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

    testWidgets('tapping BookMapPreview opens interactive pickup map sheet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      final previewFinder = find.byType(BookMapPreview);
      expect(previewFinder, findsOneWidget);
      expect(find.byType(T9AMapView), findsOneWidget);

      await tester.ensureVisible(previewFinder);
      await tester.tap(previewFinder);
      await tester.pumpAndSettle();

      expect(find.text('Pickup Locations — Atomic Habits'), findsOneWidget);
      expect(find.byType(T9AMapView), findsNWidgets(2));
    });

    testWidgets('tapping directions launches external maps when coordinates exist and warns when missing',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyLauncher = _SpyMapLauncher();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bookDetailsRepositoryProvider.overrideWithValue(
              MockBookDetailsRepository(),
            ),
            mapLauncherProvider.overrideWithValue(spyLauncher),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookDetailsScreen(
              listingId: 101,
              bookTitle: 'Atomic Habits',
              author: 'James Clear',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final dirIcon = find.byIcon(Icons.directions_outlined).first;
      await tester.ensureVisible(dirIcon);
      await tester.tap(dirIcon);
      await tester.pump();

      expect(spyLauncher.calls.length, 1);
      expect(spyLauncher.calls.single.latitude, 12.9784);
      expect(spyLauncher.calls.single.longitude, 77.6408);
      expect(spyLauncher.calls.single.label, 'Blue Tokai');

      // Missing coordinates repo -> shows explicit unavailable message & placeholder
      final missingCoordsLauncher = _SpyMapLauncher();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bookDetailsRepositoryProvider.overrideWithValue(
              _MissingCoordsBookDetailsRepository(),
            ),
            mapLauncherProvider.overrideWithValue(missingCoordsLauncher),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookDetailsScreen(
              listingId: 102,
              bookTitle: 'Atomic Habits',
              author: 'James Clear',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Location coordinates unavailable'), findsOneWidget);
      final missingDirIcon = find.byIcon(Icons.directions_outlined).first;
      await tester.ensureVisible(missingDirIcon);
      await tester.tap(missingDirIcon);
      await tester.pump();

      expect(
        find.text('Location coordinates are unavailable for Unknown Cafe.'),
        findsOneWidget,
      );
    });

    testWidgets('tapping Share invokes ShareService with book title, pricing, and deep link',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyShare = _SpyShareService();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bookDetailsRepositoryProvider.overrideWithValue(
              MockBookDetailsRepository(),
            ),
            shareServiceProvider.overrideWithValue(spyShare),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookDetailsScreen(
              listingId: 101,
              bookTitle: 'Atomic Habits',
              author: 'James Clear',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byTooltip('Share book'));
      await tester.pump();

      expect(spyShare.calls.length, 1);
      expect(spyShare.calls.single.subject, 'Atomic Habits on T9A');
      expect(spyShare.calls.single.text, contains('Atomic Habits'));
      expect(spyShare.calls.single.text, contains('James Clear'));
      expect(spyShare.calls.single.text, contains('https://tknowage.in/books/details'));
      expect(find.text('Share integration pending'), findsNothing);
    });

    testWidgets(
        'interactive option selector switches Buy/Rent, rental days, quantity, and passes chosen values to addToCart',
        (tester) async {
      RouteGuards.setAuthenticated();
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

      // Switch to Rent Book mode
      final rentTile = find.text('Rent Book');
      await tester.ensureVisible(rentTile);
      await tester.tap(rentTile);
      await tester.pump();

      // Pick 14 days duration chip
      final chip14 = find.text('14 days');
      await tester.ensureVisible(chip14);
      await tester.tap(chip14);
      await tester.pump();

      // Tap ADD to add configured rental to cart
      await tester.tap(find.text('ADD'));
      await tester.pump();

      expect(repo.addToCartCalled, isTrue);
      expect(repo.lastIsRental, isTrue);
      expect(repo.lastRentDays, 14);
      expect(repo.lastQuantity, 1);
      expect(find.textContaining('Added "Atomic Habits"'), findsOneWidget);
    });

    testWidgets(
        'shows error snackbar and stays on screen when addToCart fails',
        (tester) async {
      RouteGuards.setAuthenticated();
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

      final repo = _FailingCartBookDetailsRepository();
      await tester.pumpWidget(buildTestableScreen(repository: repo));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('ADD'));
      await tester.pump();

      expect(find.text('Insufficient stock for listing.'), findsOneWidget);
      expect(find.textContaining('Added'), findsNothing);
      expect(testNav.bookCartCalled, isFalse);
    });

    testWidgets('disables order CTA and displays Out of Stock when stock is 0',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildTestableScreen(repository: _OutOfStockBookDetailsRepository()),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Currently Out of Stock'), findsOneWidget);
      expect(find.text('ADD'), findsNothing);
    });

    testWidgets(
        'renders live vendor, publisher, and toggles wishlist heart when authenticated',
        (tester) async {
      RouteGuards.setAuthenticated();
      addTearDown(RouteGuards.reset);

      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildTestableScreen(repository: _RichVendorBookDetailsRepository()),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Sold by Vishal Saini'), findsOneWidget);
      expect(find.text('Penguin Classics'), findsOneWidget);

      await tester.tap(find.byTooltip('Add to wishlist'));
      await tester.pump();

      expect(find.byTooltip('Remove from wishlist'), findsOneWidget);
    });
  });
}

class _SpyShareService implements ShareService {
  final List<({String text, String? subject})> calls = [];

  @override
  Future<ShareOutcome> shareText({
    required String text,
    String? subject,
  }) async {
    calls.add((text: text, subject: subject));
    return ShareOutcome.shared;
  }
}

class _SpyMapLauncher extends Fake implements MapLauncher {
  final List<({double? latitude, double? longitude, String? label})> calls = [];

  @override
  Future<MapLaunchStatus> openDirections({
    required double? latitude,
    required double? longitude,
    String? label,
  }) async {
    calls.add((latitude: latitude, longitude: longitude, label: label));
    if (!UrlLauncherMapLauncher.hasValidCoordinates(latitude, longitude)) {
      return MapLaunchStatus.invalidCoordinates;
    }
    return MapLaunchStatus.launched;
  }
}

class _MissingCoordsBookDetailsRepository extends MockBookDetailsRepository {
  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    return MockBookDetailsRepository.defaultBook.copyWith(
      availabilityLocations: const [
        BookAvailabilityLocation(
          id: 'loc-missing',
          name: 'Unknown Cafe',
          distance: 'Distance unavailable',
          type: 'cafe',
        ),
      ],
    );
  }
}

class _TrackingBookDetailsRepository extends MockBookDetailsRepository {
  bool addToCartCalled = false;
  bool? lastIsRental;
  int? lastQuantity;
  int? lastRentDays;

  @override
  Future<void> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {
    addToCartCalled = true;
    lastIsRental = isRental;
    lastQuantity = quantity;
    lastRentDays = rentDays;
  }
}

class _FailingCartBookDetailsRepository extends MockBookDetailsRepository {
  @override
  Future<void> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {
    throw const ServerFailure('Insufficient stock for listing.');
  }
}

class _OutOfStockBookDetailsRepository extends MockBookDetailsRepository {
  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    return MockBookDetailsRepository.defaultBook.copyWith(stockQuantity: 0);
  }
}

class _RichVendorBookDetailsRepository extends MockBookDetailsRepository {
  bool _fav = false;

  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    return MockBookDetailsRepository.defaultBook.copyWith(
      vendor: 'Vishal Saini',
      publisher: 'Penguin Classics',
      isFavorite: _fav,
    );
  }

  @override
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async {
    _fav = !(currentBook?.isFavorite ?? _fav);
    return (currentBook ?? MockBookDetailsRepository.defaultBook).copyWith(
      isFavorite: _fav,
    );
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

