import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/book_details_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_book_details_repository.dart';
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

    test('refresh reloads book details successfully', () async {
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
    });

    test('toggleFavorite updates favorite state optimistically', () async {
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
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, false);

      await notifier.toggleFavorite();
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, true);

      await notifier.toggleFavorite();
      expect(container.read(bookDetailsControllerProvider(query)).value!.isFavorite, false);
    });

    test('addToCart completes successfully', () async {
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
      await expectLater(notifier.addToCart(isRental: false), completes);
      await expectLater(notifier.addToCart(isRental: true), completes);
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
