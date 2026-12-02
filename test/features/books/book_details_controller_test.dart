import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/book_details_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';
import 'package:tknowage/features/books/domain/models/book_details.dart';
import 'package:tknowage/features/books/presentation/providers/book_details_controller.dart';

void main() {
  group('BookDetailsController Tests', () {
    test('initial build resolves with book details data', () async {
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        buyPrice: 349,
        rentPrice: 15,
      );

      final state = await container.read(bookDetailsControllerProvider(query).future);
      expect(state.title, 'Atomic Habits');
      expect(state.author, 'James Clear');
      expect(state.isFavorite, false);
      expect(state.reviews.length, 2);
    });

    test('refresh reloads book details and keeps listingId', () async {
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        buyPrice: 349,
        rentPrice: 15,
      );
      final notifier = container.read(bookDetailsControllerProvider(query).notifier);

      await container.read(bookDetailsControllerProvider(query).future);
      await notifier.refresh();

      final state = container.read(bookDetailsControllerProvider(query));
      expect(state.hasValue, true);
      expect(state.value!.title, 'Atomic Habits');
      expect(state.value!.listingId, 101);
    });

    test('toggleFavorite updates optimistically and reverts cleanly on failure', () async {
      final repo = MockBookDetailsRepository();
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        buyPrice: 349,
        rentPrice: 15,
      );
      final notifier = container.read(bookDetailsControllerProvider(query).notifier);

      await container.read(bookDetailsControllerProvider(query).future);
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, false);

      final err1 = await notifier.toggleFavorite();
      expect(err1, isNull);
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, true);

      final err2 = await notifier.toggleFavorite();
      expect(err2, isNull);
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, false);

      // Simulate repository failure during toggle: state reverts & keeps data (not AsyncError)
      final failingRepo = _ToggleFailBookDetailsRepository();
      final failContainer = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(failingRepo),
        ],
      );
      addTearDown(failContainer.dispose);
      final failNotifier =
          failContainer.read(bookDetailsControllerProvider(query).notifier);
      await failContainer.read(bookDetailsControllerProvider(query).future);

      final failErr = await failNotifier.toggleFavorite();
      expect(failErr, 'Failed to update wishlist.');
      final afterFail = failContainer.read(bookDetailsControllerProvider(query));
      expect(afterFail.hasValue, isTrue);
      expect(afterFail.hasError, isFalse);
      expect(afterFail.value!.isFavorite, isFalse);
    });

    test('submitReview updates reviews list and average rating', () async {
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
      );
      final notifier = container.read(bookDetailsControllerProvider(query).notifier);
      await container.read(bookDetailsControllerProvider(query).future);

      final err = await notifier.submitReview(
        rating: 5,
        comment: 'Outstanding read!',
      );
      expect(err, isNull);
      final state = container.read(bookDetailsControllerProvider(query)).value!;
      expect(state.reviews.first.reviewText, 'Outstanding read!');
      expect(state.reviewsCount, 3);
    });

    test('addToCart completes successfully with quantity and rentDays', () async {
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        buyPrice: 349,
        rentPrice: 15,
      );
      final notifier = container.read(bookDetailsControllerProvider(query).notifier);

      await container.read(bookDetailsControllerProvider(query).future);
      await expectLater(
        notifier.addToCart(isRental: false, quantity: 2, rentDays: 0),
        completes,
      );
      await expectLater(
        notifier.addToCart(isRental: true, quantity: 1, rentDays: 14),
        completes,
      );
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          bookDetailsRepositoryProvider.overrideWithValue(
            MockBookDetailsRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      const query = BookDetailsQuery(
        listingId: 101,
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        buyPrice: 349,
        rentPrice: 15,
      );

      expect(
        () => container.read(bookDetailsControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}

class _ToggleFailBookDetailsRepository extends MockBookDetailsRepository {
  @override
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async {
    throw const ServerFailure('Failed to update wishlist.');
  }
}
