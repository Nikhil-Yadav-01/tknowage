import 'dart:math';
import 'dart:typed_data';

import '../../../../core/network/api_client.dart';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../domain/models/active_rental_details.dart';
import '../../domain/models/past_rental_details.dart';
import '../../domain/models/rental_history_feed_data.dart';
import '../../domain/models/rental_history_item.dart';
import '../../domain/repositories/rentals_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [RentalsRepository] for preview and automated tests.
class MockRentalsRepository implements RentalsRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  const MockRentalsRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const ActiveRentalDetails defaultActiveRentalDetails =
      ActiveRentalDetails(
    rentalId: 'atomic-habits',
    bookTitle: 'Atomic Habits',
    author: 'James Clear',
    bookImage: AppNetworkImages.bookAtomicHabits,
    categories: ['Self-Help', 'Productivity'],
    statusText: 'In Progress',
    dueInText: 'Due in 3 days',
    progress: 0.7,
    progressPercentage: '70% Complete',
    startDate: 'Started Oct 12',
    dueDate: 'Due Oct 26',
    cafeName: 'The Coffee Cup Cafe',
    cafeAddress: 'Cyber City, Phase 2, Gurugram, Haryana',
    cafeImage: AppNetworkImages.cafeCoffeeCup,
    collectionPointName: 'The Coffee Cup (Collection Point)',
    pickupDate: 'Oct 12, 2023 \u2022 10:30 AM',
    returnDueDate: 'Oct 26, 2023 \u2022 06:00 PM',
    verifiedUserName: 'Alex Reed (Verified)',
    rentalFee: '\u20B9149',
    securityDeposit: '\u20B9250',
    serviceCharge: '\u20B915',
    totalPaid: '\u20B9414',
  );

  static const PastRentalDetails defaultPastRentalDetails = PastRentalDetails(
    rentalId: 'past-psychology-of-money',
    bookTitle: 'The Psychology of Money',
    author: 'Morgan Housel',
    imageUrl:
        'https://lh3.googleusercontent.com/aida-public/AB6AXuDcNaOOtEtL4OapvxcsmLACQHqKYf9N20J4v3spYYSdKcIv-dhnlIwHGAbfgkaMCZwaM-FPJi_84pKJa-GQdY1Q80Wz3qX0SVbn3WLI3HwR-JDFS_19CKGutH5QpKogmu5bprs5tZLjUXHVhdIwNgYEGYlA15ziUJDtRyzzzk2Kr9PXp5yFZhNevXdK6nM8V1Oh4aHBffBKUAcMAUYNBhkqjbBX46C1MWQhFkxmYi2WA2FSJleMyT32nA',
    returnedDate: 'Returned Oct 12, 2023',
    rentalFee: '\u20B9249',
    securityDeposit: '\u20B9500',
    refundedDeposit: '-\u20B9500',
    totalPaid: '\u20B9249',
    cafeName: 'Blue Tokai Coffee Roasters',
    cafeAddress: 'Galleria Market, DLF Phase 4',
    cafeCity: 'Gurugram, Haryana 122002',
    timeline: [
      RentalTimelineItem(
        title: 'Order Placed',
        subtitle: 'Sep 28, 2023 \u2022 10:45 AM',
        completed: true,
      ),
      RentalTimelineItem(
        title: 'Picked up from Blue Tokai Caf\u00E9',
        subtitle: 'Sep 30, 2023 \u2022 04:12 PM',
        completed: true,
      ),
      RentalTimelineItem(
        title: 'Returned on Oct 12, 2023',
        subtitle: 'Verified at Blue Tokai Caf\u00E9 \u2022 11:30 AM',
        completed: true,
        finalStep: true,
      ),
    ],
  );

  static const List<RentalHistoryItem> defaultRentals = [
    RentalHistoryItem(
      id: 'rental-1',
      title: 'Atomic Habits',
      author: 'James Clear',
      status: 'Active',
      description: 'Active - 4 days left',
      cost: 149.0,
      image: AppNetworkImages.bookAtomicHabits,
    ),
    RentalHistoryItem(
      id: 'rental-2',
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      status: 'Completed',
      description: 'Returned on Oct 20',
      cost: 99.0,
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCUUyRIYCIHvRXDaORZqM1o9g6I8k6BeTa7T7Rt0c3yfd_Y76d25X5yKlMfjxUpxTxlO_fCVudxVwt8ztyPFroQrxEj00i7DaleONvTZHQD1PgC4GEDZ1yal-wpyV8kGvRqBer6rLyNw1zyVMlVNaEa58aFrRaK7j-sVU2xe_YrZLp3ZzYPRxS5-_9r0HAgh42xkC8U56-ouOortAC7pnPF1Jzsr2BGYNwoqAlDX4Adncr71PoQzRjhNg',
    ),
    RentalHistoryItem(
      id: 'rental-3',
      title: 'Dune',
      author: 'Frank Herbert',
      status: 'Late',
      description: 'Overdue - 2 days late',
      cost: 299.0,
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDKa7UKkFCeZfTzZTlZBWQdAJc_PKpiKu6vh00Lq_rH_57HYWWJJBbcQMRCbafB3WvZAX7n3vA4DaAOtbhpSCEpc6DWjnnNU7mjIWM-aLcNhlZNqEzLntE30aKFtm-zrLHCesJfE4HomZ-kktlH5625gTq8hf94RPbs-ArE8OUPTAzkLy1nVVWNlPbEU0eAxloBRTAfca2Wiu8Iy7-SIODiE3n3HWQp0ZSA4kmWAV_0kYkkpw1cLtKlmw',
    ),
    RentalHistoryItem(
      id: 'rental-4',
      title: 'Meditations',
      author: 'Marcus Aurelius',
      status: 'Completed',
      description: 'Returned on Sep 12',
      cost: 79.0,
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAdJQDuk9n5j09aZubgJy8hQAiYklWZ8V9wotkFfjtzS2xl8VXScbibnH-4XLJ2q495Xguw1lCsP-DoZpFZPAYR1dxYdE-87C7v75IrLNDDj7X-xpNFfBe5rAsY2322gfJMRJD8OeinBwUqrfRbDAAMsgMslFSGat52C85aYjNl5zxcy8TP0jskv-qeGeoZqyZYgByWRJyCPxda03V5SFAMylrbDhcL5wOqYkEHZAG6o7j2ZHgQwhIuZw',
    ),
  ];

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load rental history. Please check your network and try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return RentalHistoryFeedData(
        rentals: const [],
        selectedFilter: filter ?? 'All',
        searchQuery: query ?? '',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection timeout while fetching rentals. Tap Try Again to retry.',
        );
      } else if (randomVal < 0.40) {
        return RentalHistoryFeedData(
          rentals: const [],
          selectedFilter: filter ?? 'All',
          searchQuery: query ?? '',
        );
      }
    }

    return RentalHistoryFeedData(
      rentals: defaultRentals,
      selectedFilter: filter ?? 'All',
      searchQuery: query ?? '',
    );
  }

  @override
  Future<List<RentalHistoryItem>> getRentals() async {
    final feed = await getRentalHistory();
    return feed.rentals;
  }

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load active rental details. Please try again.',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection timeout while fetching rental details.',
        );
      }
    }

    if (rentalId != null && rentalId.isNotEmpty) {
      final match = defaultRentals.cast<RentalHistoryItem?>().firstWhere(
            (r) => r?.id.toLowerCase() == rentalId.toLowerCase(),
            orElse: () => null,
          );
      if (match != null) {
        return defaultActiveRentalDetails.copyWith(
          rentalId: match.id,
          bookTitle: match.title,
          author: match.author,
          bookImage: match.image,
        );
      }
      return defaultActiveRentalDetails.copyWith(rentalId: rentalId);
    }

    return defaultActiveRentalDetails;
  }

  @override
  Future<PastRentalDetails> getPastRentalDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load past rental details. Please try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const PastRentalDetails(
        rentalId: '',
        bookTitle: '',
        author: '',
        imageUrl: '',
        returnedDate: '',
        rentalFee: '',
        securityDeposit: '',
        refundedDeposit: '',
        totalPaid: '',
        cafeName: '',
        cafeAddress: '',
        cafeCity: '',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection timeout while fetching past rental details.',
        );
      }
    }

    if (bookTitle != null && bookTitle.isNotEmpty) {
      final match = defaultRentals.cast<RentalHistoryItem?>().firstWhere(
            (r) => r?.title.toLowerCase() == bookTitle.toLowerCase(),
            orElse: () => null,
          );
      if (match != null) {
        return defaultPastRentalDetails.copyWith(
          rentalId: match.id,
          bookTitle: match.title,
          author: match.author,
          imageUrl: match.image,
          returnedDate: match.description,
          totalPaid: AppFormatters.rupee(match.cost),
        );
      }
      return defaultPastRentalDetails.copyWith(bookTitle: bookTitle);
    }

    return defaultPastRentalDetails;
  }

  @override
  Future<void> submitRentalReview({
    required String rentalId,
    int? bookId,
    required int rating,
    required String review,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to submit review.');
    }
  }

  @override
  Future<void> rentAgain({
    required String rentalId,
    int? listingId,
    required String bookTitle,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to process rent again request.');
    }
  }

  @override
  Future<DownloadedFile> downloadRentalInvoice({
    int? orderId,
    String? returnNo,
  }) async {
    final label = (returnNo?.trim().isNotEmpty ?? false)
        ? 'return_$returnNo'
        : 'invoice_${orderId ?? 0}';
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4 Mock $label'.codeUnits),
      contentType: 'application/pdf',
      fileName: '$label.pdf',
    );
  }
}
