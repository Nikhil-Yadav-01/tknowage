import 'dart:math';

import '../../../../core/constants/app_options.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/app_formatters.dart';
import '../dto/book_dtos.dart';
import '../../domain/models/active_book.dart';
import '../../domain/models/history_book.dart';
import '../../domain/models/listed_book.dart';
import '../../domain/models/listing_form_data.dart';
import '../../domain/models/my_books_feed_data.dart';
import '../../domain/models/purchased_book.dart';
import '../../domain/models/wishlist_book.dart';
import '../../domain/repositories/my_books_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [MyBooksRepository] for offline preview and automated testing.
class MockMyBooksRepository implements MyBooksRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockMyBooksRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const List<ActiveBook> defaultActiveBooks = [
    ActiveBook(
      rentalId: 'RENT-8801',
      listingId: 301,
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      remainingText: '4 days remaining',
      progress: 0.65,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
      urgent: false,
    ),
    ActiveBook(
      rentalId: 'RENT-8802',
      listingId: 302,
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      remainingText: '1 day remaining',
      progress: 0.12,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
      urgent: true,
    ),
  ];

  static const List<ListedBook> defaultListedBooks = [
    ListedBook(
      title: 'The Great Gatsby',
      location: 'Brew & Bindings Cafe',
      status: 'Available',
      earned: '${AppFormatters.rupeeSymbol}2,400',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDSjiDQQkWy22cooYYV_VQlEf-d3-Rmbz91ohr7c3jvz7yNVNRSVW__PnKwNApWYGvJQUHYUCSq310ZEENOHfDJ-kwCosU7iLndDvNWtnY5NOVQUEgbn3_RzNq6_0KRTZS2CiOg09jZ1e2yYss-8dxuW9zMOlMM9zVZ-H-22fQdg8ezqsnSdv1zdflRCCsAu4aa34swLEW_Le014HXhJ6PE7WbP_V7w7YLCZ0h-3d46cxYFKR37SIA8hg',
      type: ListingStatus.available,
    ),
    ListedBook(
      title: 'Silent Spring',
      location: 'The Reading Nook',
      status: 'Rented out',
      earned: '${AppFormatters.rupeeSymbol}1,850',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCc5ISpw3fpiCFNvpyhBE5z1a49giVqIPAPIPJs-NRBUAz3jLexU92YCeqRRHxEcG8qh87FG9L1wGPciwTAwTxdd-SH8fvUpbDyAHEfj3YGtCcOUBG75ZzZpKN6I10MZXJ6aIgaxL4xiAE8dFKLJFmMBG514CMs4GnVFysd5Tor1ekfciSr_d5yypDrhUWbGAY6KlVN4XAhmJyKVhmlPUQFnZtEWVs5UDrkCjzvVnInLqiMItLYDrgOyg',
      type: ListingStatus.rentedOut,
    ),
    ListedBook(
      title: 'Dune: Deluxe Edition',
      location: 'Espresso & Epilogues',
      status: 'Pending Pick-up',
      earned: '${AppFormatters.rupeeSymbol}4,200',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBWRox3j-VMpkpQOSGUNImw_UVgCCt_oMxWezyFJyuHSiplor2icogpnq9O5-3n1WI98yklC5QW_gtjtOftb5Y87ySDURxyEYjyr0gG7zDUr6lx1VyV5thT5uMxWtscT8ANxr2pocrR8GohzQEPmcGhr3YNJ2CTCMAEiycOJu5KHXkObEEA8da3-7ULS08q3heCMiuv7DYOlPX2o7yb4mQUYPpeH5apPbe1QWrWk0qsUCKM4RL_PGkF-Q',
      type: ListingStatus.pending,
    ),
  ];

  static const List<PurchasedBook> defaultPurchasedBooks = [
    PurchasedBook(
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      purchasedOn: 'Purchased on Sep 12',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
    ),
    PurchasedBook(
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      purchasedOn: 'Purchased on Oct 05',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
    ),
  ];

  static const List<HistoryBook> defaultHistoryBooks = [
    HistoryBook(
      month: 'October 2023',
      title: 'The Whispering Shadows',
      date: 'Oct 24, 2023',
      price: '${AppFormatters.rupeeSymbol}149',
      type: HistoryType.purchase,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCXwS0TuVEan4iPxV_P1umSu3YywjLuQ15K8MN2xibH62rL6cK3TUYKfdMg3cB-IzQd2BEu_47AoFUO6xpRVRhY8MIl8SlKxeggr2ZlldZI18ZRnO-GFDawhMuyXWygzGc1kvjGx15_KQjl2NIngTtjfhxqEbJIS4uNLvdYulOsIwa7_GPhu-UyurI6IgRqc8rmjwKB4QFxiaIyvnpcYQOvFSrhNybeuWXGfsMHYv1GOLn41AAdHclQTg',
    ),
    HistoryBook(
      month: 'October 2023',
      title: 'Modern Minimalism',
      date: 'Oct 12, 2023',
      price: '${AppFormatters.rupeeSymbol}35',
      type: HistoryType.rental,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDlgY0ue6G6gGeV-IUP5Eqh_5UzAwbEYrfjQJjLmtKG8vpfl9JxJs9x-2Ch8kzjfu6rfdrpxpwEPfmcdQXsLrPbsCw-ZN0afM-02a5xskfuV5HdOv8KRIY9m70blz2uqUxnC3wH7kY_u_E2TtD6XMZoZeE3mObOqhZaGRpNaDgBWWnTT-LozjlRsfUUye3m3-QWdwfz_sTwM2nB0nR5JvobprrEY-whLDpq9M8cC72O6uqCuUTOauhVtg',
    ),
    HistoryBook(
      month: 'September 2023',
      title: 'The Secret Orchard',
      date: 'Sep 28, 2023',
      price: '${AppFormatters.rupeeSymbol}180',
      type: HistoryType.purchase,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBNDiMTDOCR3kNK00Xv4bqGJLfn3XdoMKsOOLa8mlXNk9oLKT-hlXvbRYvbYIN6Zp5TJJNt0uq_C0yTx4fsq3HEXP2CWsPaodi_dGMNrOaY42m2C10m5NYMIjsn3Xc5u7Za7zX7N2ZyaAJoQYl_UoXnoUgMWPB7YS-CTp8rcWdTfSkkYBJV8BPNr-JKpchYSE0AR6tUB5oesQ52jMsINDFltMFtl39yInMWub692zfI3oTYMbHm1u0bsw',
    ),
    HistoryBook(
      month: 'September 2023',
      title: 'Neon Horizon',
      date: 'Sep 05, 2023',
      price: '${AppFormatters.rupeeSymbol}42',
      type: HistoryType.rental,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA8qnNtevWHAbfbbq3oMX--R6IGvMp1YSE184Bfv7CyCnTBXSYMaZ7rfUZlr3jR3f6hNkK9EOwgUYAB9trwSMsUNDiWA4rOgt63TF4BYQn3nMKWP5UqAuwivmM8y0TSOPM9jnF1JLIG4f177w_s8qxcyxsf_peY1KHBofML8jmUJhxuigOfjK6C4hCgPWwZ4fFO6Wdm25LS0MHRjGU0hQJsC3ZIL9i-vvMDh-pm4guVSz0pukD3mmGgxQ',
    ),
  ];

  static const List<WishlistBook> defaultWishlistBooks = [
    WishlistBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDcftVG_qWocDaxu5q7PJow4jHiUogQE7XTGiF7kfr8_rKy3Pqjy3_W-vgoEHQtABcp8bzg3LBnDDnmfiqu6yyKWuVLIFMdFTQCEgBFF_Ji92YdtR3_i0KlvhrhGupMOUt3tTHDY4fLx2qXOVoYRafw2YACjhhBfRsXeIPri5Sq3iGfblhgDq78_rL9LL-S7Gj3kJNsje7AhwlMpo9sjD6ij2xq5JjTNmyRxZYeR5YGPD2CbXw6sa5GDQ',
    ),
    WishlistBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBDqJInGHvFg-HWo85OExY1LpMDN1PsJDLv7K7MxXzBaYcPKw8w4RKJRDTLtDC-O_hQK78cEYmXhgBKjm7k5e_H0SQDX-DPst3ddEnServYV-cgDtB9OtJJtTy3X34W9snX4BhVhd_KmNjNbOU9p6oOao10zvzELr6joM8RA2SFqms0CELXRYkyOLBYhvUtqWP0DV7Rr154yNovrJP4pwZ98__zPz7uNdrlTpx3kekgN39TKDaD3bNOUQ',
    ),
    WishlistBook(
      title: 'Start With Why',
      author: 'Simon Sinek',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCXVFFfRJBBuJ3Foy4kxSxddn0yONZ1gzUPkyXb4VorgCm8FOxS8S9_hH34QQ2xMH_9dGsqPExYQgvgr6zh-4JcZWwS8KzZ8mQg46T7IUIBKcR-4iwIoNAo1_pzutfD1NqLGjhYa_5JW92PCIKVZscw6DgXx5uo5_rGBPOIbZAwR7LZADzGTawxEX-EpwH8onUKDP1r_TMh_Jiah35PnY8Dj0QAEiZovdCcwkTKsuZLlLtFvFldqoxOyw',
    ),
    WishlistBook(
      title: 'Thinking, Fast and Slow',
      author: 'Daniel Kahneman',
      rentPrice: '${AppFormatters.rupeeSymbol}18/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDPtr6bkzrh-K8dRhB_l4rgDp5hI5koFx7wa7Vv9nvlzk4-5jl28iODV7Uso0QzFDPeFz0ZOYM9sNxmiF9ifwVULYUqQVhT3qNFXONfB1urhkcL2gkRyKbwAR0jJU4YKFV3sxrn8c3PaiSvO9NZ19pt8tv61LPn61PL0ogCveWOTMfp8xIoVX_7ybIRqvNe15SI1xRb3Xr1qLeXr_-yNt7IRv0P2_fVgo5fEmXv5TH-_pOJ2EfX85xe6A',
    ),
  ];

  late final List<ActiveBook> _active = List.of(defaultActiveBooks);
  late final List<ListedBook> _listed = List.of(defaultListedBooks);
  late final List<PurchasedBook> _purchased = List.of(defaultPurchasedBooks);
  late final List<HistoryBook> _history = List.of(defaultHistoryBooks);
  late final List<WishlistBook> _wishlist = List.of(defaultWishlistBooks);

  @override
  Future<MyBooksFeedData> getMyBooksFeed() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to load my books feed.', 500);
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const MyBooksFeedData(
        activeBooks: [],
        listedBooks: [],
        purchasedBooks: [],
        historyBooks: [],
        wishlistBooks: [],
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return const MyBooksFeedData(
          activeBooks: [],
          listedBooks: [],
          purchasedBooks: [],
          historyBooks: [],
          wishlistBooks: [],
        );
      }
    }

    return MyBooksFeedData(
      activeBooks: List.unmodifiable(_active),
      listedBooks: List.unmodifiable(_listed),
      purchasedBooks: List.unmodifiable(_purchased),
      historyBooks: List.unmodifiable(_history),
      wishlistBooks: List.unmodifiable(_wishlist),
    );
  }

  @override
  Future<List<ActiveBook>> getActiveBooks() async {
    final feed = await getMyBooksFeed();
    return feed.activeBooks;
  }

  @override
  Future<List<ListedBook>> getListedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.listedBooks;
  }

  @override
  Future<List<PurchasedBook>> getPurchasedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.purchasedBooks;
  }

  @override
  Future<List<HistoryBook>> getHistoryBooks() async {
    final feed = await getMyBooksFeed();
    return feed.historyBooks;
  }

  @override
  Future<List<WishlistBook>> getWishlistBooks() async {
    final feed = await getMyBooksFeed();
    return feed.wishlistBooks;
  }

  @override
  Future<void> removeFromWishlist(WishlistBook book) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to remove from wishlist.', 500);
    }
    _wishlist.removeWhere((b) => b.title == book.title);
  }

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to move book to cart.', 500);
    }
  }

  @override
  Future<void> removeListing(ListedBook book) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to remove listing.', 500);
    }
    _listed.removeWhere((b) => b.title == book.title);
  }

  @override
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to update listing.', 500);
    }
    final index = _listed.indexWhere(
      (b) => (book.listingId != null && b.listingId != null)
          ? b.listingId == book.listingId
          : b.title == book.title,
    );
    if (index >= 0) {
      _listed[index] = _listed[index].copyWith(
        price: request.price,
        rentPerDay: request.rentPerDay,
        listingTypeId: request.listingTypeId,
        condition: request.condition,
        stockQuantity: request.stock,
      );
    }
  }

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to add listing.', 500);
    }
    _listed.insert(
      0,
      ListedBook(
        title: request.title,
        location: 'My Bookshelf',
        status: 'Available',
        earned: '₹0.00',
        imageUrl: request.coverImage ??
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDSjiDQQkWy22cooYYV_VQlEf-d3-Rmbz91ohr7c3jvz7yNVNRSVW__PnKwNApWYGvJQUHYUCSq310ZEENOHfDJ-kwCosU7iLndDvNWtnY5NOVQUEgbn3_RzNq6_0KRTZS2CiOg09jZ1e2yYss-8dxuW9zMOlMM9zVZ-H-22fQdg8ezqsnSdv1zdflRCCsAu4aa34swLEW_Le014HXhJ6PE7WbP_V7w7YLCZ0h-3d46cxYFKR37SIA8hg',
        type: ListingStatus.available,
      ),
    );
  }

  @override
  Future<List<String>> getBookCategories() async {
    return AppOptions.bookListingCategories;
  }

  @override
  Future<List<BookCategoryOption>> getCategories() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to load categories.', 500);
    }
    return [
      for (var i = 0; i < AppOptions.bookListingCategories.length; i++)
        BookCategoryOption(
          id: i + 1,
          name: AppOptions.bookListingCategories[i],
        ),
    ];
  }

  @override
  Future<List<ListingTypeOption>> getListingTypes() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to load listing types.', 500);
    }
    return const [
      ListingTypeOption(
        id: 1,
        name: 'Sale',
        description: 'Book can only be purchased',
      ),
      ListingTypeOption(
        id: 2,
        name: 'Rent',
        description: 'Book can only be rented',
      ),
      ListingTypeOption(
        id: 3,
        name: 'SaleAndRent',
        description: 'Book can be purchased as well as rented',
      ),
      ListingTypeOption(
        id: 4,
        name: 'Donation',
        description: 'Book is given free; buyer pays only delivery',
      ),
    ];
  }

  @override
  Future<ListingEditDraft> getListingForEdit(ListedBook book) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to load listing details.', 500);
    }
    return ListingEditDraft(
      listingId: book.listingId ?? 1,
      title: book.title,
      author: 'Mock Author',
      status: book.status,
      rejectionReason: book.rejectionReason,
      price: book.price ?? 299.0,
      rentPerDay: book.rentPerDay ?? 15.0,
      listingTypeId: book.listingTypeId ?? 3,
      condition: book.condition ?? 'Good',
      isOnlineAvailable: true,
      isPhysicalAvailable: true,
      latitude: book.latitude ?? 12.9352,
      longitude: book.longitude ?? 77.6245,
      stock: book.stockQuantity ?? 1,
      coverImage: book.imageUrl.isNotEmpty ? book.imageUrl : null,
      images: book.imageUrl.isNotEmpty ? [book.imageUrl] : const [],
      description: 'Mock listing description.',
    );
  }

  @override
  Future<List<String>> uploadBookImages(
    List<ListingImageUpload> uploads,
  ) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to upload images.', 500);
    }
    return [
      for (final upload in uploads) '/images/books/${upload.fileName}',
    ];
  }
}
