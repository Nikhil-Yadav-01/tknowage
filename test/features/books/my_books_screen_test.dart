import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/data/dto/book_dtos.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';
import 'package:tknowage/features/books/data/repositories/my_books_repository_provider.dart';
import 'package:tknowage/features/books/domain/models/active_book.dart';
import 'package:tknowage/features/books/domain/models/history_book.dart';
import 'package:tknowage/features/books/domain/models/listed_book.dart';
import 'package:tknowage/features/books/domain/models/listing_form_data.dart';
import 'package:tknowage/features/books/domain/models/my_books_feed_data.dart';
import 'package:tknowage/features/books/domain/models/purchased_book.dart';
import 'package:tknowage/features/books/domain/models/wishlist_book.dart';
import 'package:tknowage/features/books/domain/repositories/my_books_repository.dart';
import 'package:tknowage/features/books/presentation/my_books_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/listed_book_details_sheet.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_active_tab.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_listed_tab.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_loading_skeleton.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_summary_card.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_tab_bar.dart';
import 'package:tknowage/features/books/presentation/widgets/my_books_wishlist_tab.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class _SpyBookDetailsNavService extends Fake implements AppNavigationService {
  int? openedListingId;
  String? openedTitle;
  String? openedAuthor;

  @override
  void toBookDetails(
    BuildContext context, {
    required int listingId,
    required String bookTitle,
    required String author,
    double? buyPrice,
    double? rentPrice,
    String? coverImageUrl,
    int? listingTypeId,
    String? condition,
    double? securityMoney,
  }) {
    openedListingId = listingId;
    openedTitle = bookTitle;
    openedAuthor = author;
  }
}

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
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {}

  @override
  Future<void> addListing(AddBookRequestDto request) async {}

  @override
  Future<List<String>> getBookCategories() async => const ['Fiction'];

  @override
  Future<List<BookCategoryOption>> getCategories() async =>
      const [BookCategoryOption(id: 1, name: 'Fiction')];

  @override
  Future<List<ListingTypeOption>> getListingTypes() async =>
      const [ListingTypeOption(id: 1, name: 'Sale')];

  @override
  Future<ListingEditDraft> getListingForEdit(ListedBook book) async {
    return ListingEditDraft(
      listingId: book.listingId ?? 1,
      title: book.title,
      author: '',
      status: book.status,
      price: book.price ?? 0,
      listingTypeId: book.listingTypeId ?? 1,
      latitude: 0,
      longitude: 0,
      stock: book.stockQuantity ?? 1,
    );
  }

  @override
  Future<List<String>> uploadBookImages(
    List<ListingImageUpload> uploads,
  ) async =>
      const [];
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
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {}

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    throw const SocketException('Connection lost');
  }

  @override
  Future<List<String>> getBookCategories() async => const ['Fiction'];

  @override
  Future<List<BookCategoryOption>> getCategories() async =>
      const [BookCategoryOption(id: 1, name: 'Fiction')];

  @override
  Future<List<ListingTypeOption>> getListingTypes() async =>
      const [ListingTypeOption(id: 1, name: 'Sale')];

  @override
  Future<ListingEditDraft> getListingForEdit(ListedBook book) async {
    return ListingEditDraft(
      listingId: book.listingId ?? 1,
      title: book.title,
      author: '',
      status: book.status,
      price: book.price ?? 0,
      listingTypeId: book.listingTypeId ?? 1,
      latitude: 0,
      longitude: 0,
      stock: book.stockQuantity ?? 1,
    );
  }

  @override
  Future<List<String>> uploadBookImages(
    List<ListingImageUpload> uploads,
  ) async =>
      const [];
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
      expect(find.text('History'), findsNothing);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Listed'), findsOneWidget);
      expect(find.text('Purchased'), findsOneWidget);
      expect(find.text('Wishlist'), findsOneWidget);
      expect(find.byType(MyBooksActiveTab), findsOneWidget);
      expect(find.text('The Quiet Mind'), findsOneWidget);
      expect(find.text('Extend Rental'), findsNothing);
      expect(find.text('Return Book'), findsWidgets);
      expect(find.text('Rental Period'), findsWidgets);
      expect(find.text('Reading Progress'), findsNothing);
    });

    testWidgets('Listed tab displays Rejected status badge and rejection reason',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedMyBooksRepository();
      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [
            ListedBook(
              listingId: 1117,
              title: 'QA Book',
              location: 'Reason: not good condition',
              status: 'Rejected',
              earned: '₹0',
              imageUrl: '',
              type: ListingStatus.rejected,
              rejectionReason: 'not good condition',
            ),
          ],
          purchasedBooks: [],
          historyBooks: [],
          wishlistBooks: [],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Listed'));
      await tester.pumpAndSettle();

      // Card shows moderate data only: no rejection reason, no more-vert button
      expect(find.text('REJECTED'), findsOneWidget);
      expect(find.text('Reason: not good condition'), findsNothing);
      expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
      expect(find.text('BOOK LISTINGS'), findsOneWidget);
      expect(find.text('ACTIVE LISTINGS'), findsNothing);

      // Tapping the card opens the full details bottom sheet with rejection reason & actions
      await tester.tap(find.text('QA Book'));
      await tester.pumpAndSettle();
      expect(find.byType(ListedBookDetailsSheet), findsOneWidget);
      expect(find.text('Reason: not good condition'), findsOneWidget);
      expect(find.text('Edit Listing'), findsOneWidget);
      expect(find.text('View Book Page'), findsOneWidget);
      expect(find.text('Remove Listing'), findsOneWidget);
    });

    testWidgets('Listed card shows conditional type/author/price fields and sheet reveals full details',
        (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedMyBooksRepository();
      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [
            ListedBook(
              listingId: 601,
              title: 'Dune',
              author: 'Frank Herbert',
              location: 'Agra, UP',
              status: 'Available',
              earned: '₹750',
              imageUrl: '',
              type: ListingStatus.available,
              price: 499,
              rentPerDay: 25,
              listingTypeId: 3,
              listingTypeName: 'SaleAndRent',
              condition: 'New',
              stockQuantity: 4,
              isOnlineAvailable: true,
              isPhysicalAvailable: true,
            ),
            ListedBook(
              listingId: 602,
              title: 'Rent Only Book',
              location: '',
              status: 'Available',
              earned: '₹120',
              imageUrl: '',
              type: ListingStatus.available,
              price: 300, // Must stay hidden because listingTypeId == 2
              rentPerDay: 15,
              listingTypeId: 2,
            ),
            ListedBook(
              listingId: 603,
              title: 'Sale Only Book',
              location: '',
              status: 'Available',
              earned: '₹500',
              imageUrl: '',
              type: ListingStatus.available,
              price: 500,
              rentPerDay: 20, // Must stay hidden because listingTypeId == 1
              listingTypeId: 1,
            ),
          ],
          purchasedBooks: [],
          historyBooks: [],
          wishlistBooks: [],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Listed'));
      await tester.pumpAndSettle();

      // Sale & Rent card shows both prices, author, and type pill
      expect(find.text('SALE & RENT'), findsOneWidget);
      expect(find.text('by Frank Herbert'), findsOneWidget);
      expect(find.textContaining('Sale: ₹499'), findsOneWidget);
      expect(find.textContaining('Rent: ₹25/day'), findsOneWidget);

      // Rent-only hides Sale: even if price is populated
      expect(find.textContaining('Sale: ₹300'), findsNothing);
      expect(find.textContaining('Rent: ₹15/day'), findsOneWidget);

      // Sale-only hides Rent: even if rentPerDay is populated
      expect(find.textContaining('Sale: ₹500'), findsOneWidget);
      expect(find.textContaining('Rent: ₹20/day'), findsNothing);

      // Condition, stock, and availability are inside the details sheet, not on the card
      expect(find.text('Online & Physical'), findsNothing);
      await tester.tap(find.text('Dune'));
      await tester.pumpAndSettle();

      expect(find.byType(ListedBookDetailsSheet), findsOneWidget);
      expect(find.text('#601'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Online & Physical'), findsOneWidget);
      expect(find.text('Agra, UP'), findsOneWidget);
      expect(tester.takeException(), isNull);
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
      expect(find.text('View All'), findsNothing);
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

    testWidgets(
        'Purchased tab renders cards cleanly without Read Now or Download buttons',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedMyBooksRepository();
      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [],
          purchasedBooks: [
            PurchasedBook(
              listingId: 502,
              title: 'The Alchemist',
              author: 'Paulo Coelho',
              purchasedOn: 'Purchased on Dec 14',
              imageUrl: '',
            ),
          ],
          historyBooks: [],
          wishlistBooks: [],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Purchased'));
      await tester.pumpAndSettle();

      expect(find.text('The Alchemist'), findsOneWidget);
      expect(find.text('Paulo Coelho'), findsOneWidget);
      expect(find.text('Purchased on Dec 14'), findsOneWidget);
      expect(find.text('Lifetime Access'), findsOneWidget);
      expect(find.text('Read Now'), findsNothing);
      expect(find.text('Download'), findsNothing);
    });

    testWidgets(
        'tapping a Purchased book card navigates to BookDetails with listingId',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final previousService = AppNavigator.service;
      final spyNav = _SpyBookDetailsNavService();
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = previousService);

      final delayedRepo = DelayedMyBooksRepository();
      await tester.pumpWidget(
        createMyBooksScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [],
          purchasedBooks: [
            PurchasedBook(
              listingId: 502,
              title: 'The Alchemist',
              author: 'Paulo Coelho',
              purchasedOn: 'Purchased on Dec 14',
              imageUrl: 'https://api.tknowage.in/images/alchemist.jpg',
            ),
          ],
          historyBooks: [],
          wishlistBooks: [],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Purchased'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('The Alchemist'));
      await tester.pump();

      expect(spyNav.openedListingId, 502);
      expect(spyNav.openedTitle, 'The Alchemist');
      expect(spyNav.openedAuthor, 'Paulo Coelho');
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
