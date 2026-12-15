import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/book_availability_location.dart';
import '../../domain/models/book_details.dart';
import '../../domain/models/book_review.dart';
import '../../domain/repositories/book_details_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [BookDetailsRepository] for offline preview and automated testing.
class MockBookDetailsRepository implements BookDetailsRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockBookDetailsRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const BookDetails defaultBook = BookDetails(
    id: 'book-atomic-habits',
    listingId: 1,
    title: 'Atomic Habits',
    author: 'James Clear',
    category: 'Self-help',
    buyPrice: 349,
    rentPrice: 15,
    rating: 4.8,
    reviewsCount: 2410,
    pages: 320,
    language: 'English',
    publisher: 'Avery Publishing',
    publishedDate: 'October 2018',
    edition: "Hardcover Collector's Ed.",
    coverImageUrl: AppNetworkImages.bookAtomicHabits,
    summary:
        'No matter your goals, Atomic Habits offers a proven framework for improving—every day. James Clear, one of the world\'s leading experts on habit formation, reveals practical strategies that will teach you exactly how to form good habits, break bad ones, and master the tiny behaviors that lead to remarkable results.',
    extraSummary:
        ' Drawing on proven ideas from biology, psychology, and neuroscience, the book provides a practical guide for making good habits inevitable and bad habits impossible.',
    isFavorite: false,
    reviews: [
      BookReview(
        id: 'rev-001',
        authorName: 'Elena Rodriguez',
        avatarUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAo_TDlFjcTmMnoQqPtMOOG9wvHi3xbdgIR7mTMopbC244bp-Y0_a05EETdLSwqSWqD19srWhCU-wt5awkTAa_vmNWtk0wUHS4konNYjlGKEMXCg0F69NZulexvku2mM6EZ2wzvm0KfeDUXCJiKztNOODwMoRC6fKyoBObXYJHWdR5SlNDqBGfEJcI0eh5hdnoSEBFIjW6S9Fc3iEYHTJ5JAP-rWpVpahEw3E0F3VZ8Vj138dyzA95aJA',
        rating: 5.0,
        timeAgo: '2 days ago',
        reviewText:
            'The 1% rule changed my perspective on progress. A must-read for anyone feeling stuck.',
      ),
      BookReview(
        id: 'rev-002',
        authorName: 'Marcus Chen',
        avatarUrl: null,
        rating: 4.5,
        timeAgo: '1 week ago',
        reviewText:
            'Practical systems thinking applied to personal habits. Actionable from page one.',
      ),
    ],
    availabilityLocations: [
      BookAvailabilityLocation(
        id: 'loc-001',
        name: 'Blue Tokai',
        distance: '0.8 km away',
        type: 'cafe',
        latitude: 12.9784,
        longitude: 77.6408,
      ),
      BookAvailabilityLocation(
        id: 'loc-002',
        name: 'Third Wave Coffee',
        distance: '1.2 km away',
        type: 'cafe',
        latitude: 12.9352,
        longitude: 77.6245,
      ),
    ],
  );

  late BookDetails _currentDetails = defaultBook;

  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load book details. Please check your connection and try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const BookDetails(
        id: '',
        listingId: 0,
        title: '',
        author: '',
        buyPrice: 0,
        rentPrice: 0,
        summary: '',
        extraSummary: '',
        reviews: [],
        availabilityLocations: [],
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return const BookDetails(
          id: '',
          listingId: 0,
          title: '',
          author: '',
          buyPrice: 0,
          rentPrice: 0,
          summary: '',
          extraSummary: '',
          reviews: [],
          availabilityLocations: [],
        );
      }
    }

    if (bookTitle.toLowerCase().contains('atomic')) {
      return _currentDetails.copyWith(
        listingId: listingId ?? _currentDetails.listingId,
        title: 'Atomic Habits',
        author: 'James Clear',
        coverImageUrl: AppNetworkImages.bookAtomicHabits,
        securityMoney: 120.0,
        condition: 'Like New',
        listingTypeId: 3,
        listingTypeName: 'Sale & Rent',
      );
    }

    final String cleanTitle = bookTitle.isEmpty ? 'The Psychology of Money' : bookTitle;
    final double computedBuy = defaultBuyPrice ?? 299;
    final double computedRent = defaultRentPrice ?? 15;
    final double deposit = (computedBuy * 0.4).roundToDouble();

    _currentDetails = _currentDetails.copyWith(
      id: 'book-${cleanTitle.toLowerCase().replaceAll(' ', '-')}',
      listingId: listingId ?? _currentDetails.listingId,
      title: cleanTitle,
      author: author ?? _currentDetails.author,
      buyPrice: computedBuy,
      rentPrice: computedRent,
      securityMoney: deposit,
      condition: 'Like New',
      edition: 'Paperback 2nd Ed.',
      publisher: 'HarperCollins',
      language: 'English',
      pages: 280,
      listingTypeId: 3,
      listingTypeName: 'Sale & Rent',
      summary: 'An insightful exploration of how people think about wealth, greed, and happiness, and the critical decisions that shape personal success.',
      coverImageUrl: AppNetworkImages.coverForTitle(cleanTitle),
    );

    return _currentDetails;
  }

  @override
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to update favorite status.');
    }

    final base = currentBook ?? _currentDetails;
    _currentDetails = base.copyWith(isFavorite: !base.isFavorite);
    return _currentDetails;
  }

  @override
  Future<bool> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to add book to cart.');
    }
    return true;
  }

  @override
  Future<List<BookReview>> submitReview({
    required int bookId,
    required int rating,
    required String comment,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow) {
      throw const ServerFailure('Failed to submit review.');
    }

    final added = BookReview(
      id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
      authorName: 'You',
      rating: rating.toDouble(),
      timeAgo: 'Just now',
      reviewText: comment.trim(),
    );
    final updated = [added, ..._currentDetails.reviews];
    _currentDetails = _currentDetails.copyWith(
      reviews: updated,
      reviewsCount: updated.length,
    );
    return updated;
  }
}
