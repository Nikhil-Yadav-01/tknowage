import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_my_books_repository.dart';
import 'package:tknowage/features/books/data/repositories/my_books_repository_provider.dart';
import 'package:tknowage/features/books/data/dto/book_dtos.dart';
import 'package:tknowage/features/books/domain/models/active_book.dart';
import 'package:tknowage/features/books/domain/models/history_book.dart';
import 'package:tknowage/features/books/domain/models/listed_book.dart';
import 'package:tknowage/features/books/domain/models/listing_form_data.dart';
import 'package:tknowage/features/books/domain/models/my_books_feed_data.dart';
import 'package:tknowage/features/books/domain/models/my_books_tab.dart';
import 'package:tknowage/features/books/domain/models/purchased_book.dart';
import 'package:tknowage/features/books/domain/models/wishlist_book.dart';
import 'package:tknowage/features/books/domain/repositories/my_books_repository.dart';
import 'package:tknowage/features/books/presentation/providers/my_books_controller.dart';

class FailingMyBooksRepository implements MyBooksRepository {
  @override
  Future<MyBooksFeedData> getMyBooksFeed() async {
    throw const ServerFailure('Database error', 500);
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
  Future<void> removeFromWishlist(WishlistBook book) async {
    throw const ServerFailure('Failed to remove', 500);
  }

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {
    throw const ServerFailure('Failed to move to cart', 500);
  }

  @override
  Future<void> removeListing(ListedBook book) async {
    throw const ServerFailure('Failed to remove listing', 500);
  }

  @override
  Future<void> updateListing(
    ListedBook book,
    UpdateListingRequestDto request,
  ) async {
    throw const ServerFailure('Failed to update listing', 500);
  }

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    throw const ServerFailure('Failed to add listing', 500);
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
    throw const ServerFailure('Failed to load listing', 500);
  }

  @override
  Future<List<String>> uploadBookImages(
    List<ListingImageUpload> uploads,
  ) async {
    throw const ServerFailure('Failed to upload images', 500);
  }
}

void main() {
  group('MyBooksController Tests', () {
    test('initial build resolves with feed data and active tab', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});

      final initial = container.read(myBooksControllerProvider);
      expect(initial, isA<AsyncLoading<MyBooksFeedData>>());

      final data = await container.read(myBooksControllerProvider.future);
      expect(data.activeBooks.length, 2);
      expect(data.selectedTab, MyBooksTab.active);

      final state = container.read(myBooksControllerProvider);
      expect(state, isA<AsyncData<MyBooksFeedData>>());
    });

    test('selectTab updates selectedTab in state and controller', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});
      await container.read(myBooksControllerProvider.future);

      container
          .read(myBooksControllerProvider.notifier)
          .selectTab(MyBooksTab.wishlist);

      final state = container.read(myBooksControllerProvider);
      expect(state.value?.selectedTab, MyBooksTab.wishlist);
      expect(
        container.read(myBooksControllerProvider.notifier).selectedTab,
        MyBooksTab.wishlist,
      );
    });

    test('removeFromWishlist optimistically removes item', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});
      final data = await container.read(myBooksControllerProvider.future);
      final targetBook = data.wishlistBooks.first;

      await container
          .read(myBooksControllerProvider.notifier)
          .removeFromWishlist(targetBook);

      final state = container.read(myBooksControllerProvider);
      expect(
        state.value?.wishlistBooks.any((b) => b.title == targetBook.title),
        false,
      );
    });

    test('removeListing optimistically removes item', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});
      final data = await container.read(myBooksControllerProvider.future);
      final targetBook = data.listedBooks.first;

      await container
          .read(myBooksControllerProvider.notifier)
          .removeListing(targetBook);

      final state = container.read(myBooksControllerProvider);
      expect(
        state.value?.listedBooks.any((b) => b.title == targetBook.title),
        false,
      );
    });

    test('refresh reloads feed data', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});
      await container.read(myBooksControllerProvider.future);

      await container.read(myBooksControllerProvider.notifier).refresh();

      final state = container.read(myBooksControllerProvider);
      expect(state, isA<AsyncData<MyBooksFeedData>>());
      expect(state.value?.activeBooks.length, 2);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            FailingMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<MyBooksFeedData>? capturedState;
      container.listen(myBooksControllerProvider, (_, next) {
        capturedState = next;
      });

      try {
        await container.read(myBooksControllerProvider.future);
      } catch (_) {}

      expect(capturedState, isA<AsyncError<MyBooksFeedData>>());
      expect(capturedState?.error, isA<ServerFailure>());
    });

    test('syncs tab from myBooksSelectedTabProvider before and after build', () async {
      final container = ProviderContainer(
        overrides: [
          myBooksRepositoryProvider.overrideWithValue(
            MockMyBooksRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(myBooksSelectedTabProvider.notifier).state =
          MyBooksTab.listed;
      container.listen(myBooksControllerProvider, (_, _) {});

      final initialData = await container.read(myBooksControllerProvider.future);
      expect(initialData.selectedTab, MyBooksTab.listed);

      container.read(myBooksSelectedTabProvider.notifier).state =
          MyBooksTab.purchased;
      expect(
        container.read(myBooksControllerProvider).value?.selectedTab,
        MyBooksTab.purchased,
      );
    });

    test('removeFromWishlist and removeListing roll back AsyncData and return error message on failure', () async {
      final failingActionRepo = _FailingMutationMyBooksRepository();
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(failingActionRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(myBooksControllerProvider, (_, _) {});
      final data = await container.read(myBooksControllerProvider.future);

      final wishErr = await container
          .read(myBooksControllerProvider.notifier)
          .removeFromWishlist(data.wishlistBooks.first);
      expect(wishErr, isNotNull);
      expect(container.read(myBooksControllerProvider), isA<AsyncData<MyBooksFeedData>>());
      expect(
        container.read(myBooksControllerProvider).value?.wishlistBooks.length,
        data.wishlistBooks.length,
      );

      final listErr = await container
          .read(myBooksControllerProvider.notifier)
          .removeListing(data.listedBooks.first);
      expect(listErr, isNotNull);
      expect(container.read(myBooksControllerProvider), isA<AsyncData<MyBooksFeedData>>());
      expect(
        container.read(myBooksControllerProvider).value?.listedBooks.length,
        data.listedBooks.length,
      );
    });

    test('createListing blocks users whose KYC is not approved & bank-updated', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestPendingSessionNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
        ],
      );
      addTearDown(container.dispose);

      final err = await container
          .read(myBooksControllerProvider.notifier)
          .createListing(
            const AddBookRequestDto(
              title: 'Clean Code',
              author: 'Robert Martin',
              categoryName: 'Technology',
              price: 400,
              listingType: 1,
              condition: 'Good',
              latitude: 0,
              longitude: 0,
              stock: 1,
            ),
          );
      expect(err, isNotNull);
      expect(err, contains('pending admin approval'));
    });

    test('updateListing blocks unverified users and refreshes feed on success', () async {
      final unverifiedContainer = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestPendingSessionNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
        ],
      );
      addTearDown(unverifiedContainer.dispose);

      const sampleBook = ListedBook(
        listingId: 404,
        title: 'Clean Code',
        location: 'Shelf A',
        status: 'Available',
        earned: '₹0',
        imageUrl: '',
        type: ListingStatus.available,
        price: 350,
        listingTypeId: 1,
        stockQuantity: 1,
      );
      const updateDto = UpdateListingRequestDto(
        price: 420,
        rentPerDay: 20,
        listingTypeId: 3,
        condition: 'New',
        latitude: 0,
        longitude: 0,
        stock: 3,
      );

      final blockedErr = await unverifiedContainer
          .read(myBooksControllerProvider.notifier)
          .updateListing(sampleBook, updateDto);
      expect(blockedErr, contains('pending admin approval'));

      final verifiedContainer = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          myBooksRepositoryProvider.overrideWithValue(MockMyBooksRepository()),
        ],
      );
      addTearDown(verifiedContainer.dispose);

      final initial =
          await verifiedContainer.read(myBooksControllerProvider.future);
      final target = initial.listedBooks.first;
      final okErr = await verifiedContainer
          .read(myBooksControllerProvider.notifier)
          .updateListing(target, updateDto);
      expect(okErr, isNull);
    });
  });
}

class _FailingMutationMyBooksRepository extends MockMyBooksRepository {
  @override
  Future<void> removeFromWishlist(WishlistBook book) async {
    throw const ServerFailure('Wishlist remove failed', 500);
  }

  @override
  Future<void> removeListing(ListedBook book) async {
    throw const ServerFailure('Listing update failed', 500);
  }
}

class _TestVerifiedSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_verified',
          name: 'Verified Lister',
          email: 'lister@example.com',
          phoneNumber: '9876543210',
          token: 'jwt_verified',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

class _TestPendingSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_pending',
          name: 'Pending Lister',
          email: 'pending@example.com',
          phoneNumber: '9455366424',
          token: 'jwt_pending',
          isPhoneVerified: true,
          isKycVerified: false,
          verificationProgress: VerificationProgress(
            isPhoneVerified: true,
            isAadhaarCompleted: true,
            isBankDetailsAdded: true,
            serverKycStatus: ServerKycStatus.pending,
          ),
        ),
        isGuest: false,
      );
}
