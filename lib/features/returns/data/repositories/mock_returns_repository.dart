import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/return_book_order.dart';
import '../../domain/repositories/returns_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [ReturnsRepository] for preview and tests.
class MockReturnsRepository implements ReturnsRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  const MockReturnsRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const ReturnBookOrder defaultReturnOrder = ReturnBookOrder(
    rentalId: 'rental-midnight-library',
    bookTitle: 'The Midnight Library',
    author: 'Matt Haig',
    dueText: 'Due in 2 days',
    bookImageUrl: AppNetworkImages.bookMidnightLibrary,
    selectedMethod: ReturnMethod.cafeDrop,
    partnerCafeName: 'Blue Bottle, Soho',
    partnerCafeAddress: '123 Brew St, Soho, London',
    partnerCafeTiming: 'Open until 8:00 PM',
    rewardPointsEarned: 50,
    rewardTreeCount: 1,
  );

  @override
  Future<ReturnBookOrder> getReturnOrderDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load return details. Please try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const ReturnBookOrder(
        rentalId: '',
        bookTitle: '',
        author: '',
        dueText: '',
        bookImageUrl: '',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection timeout while loading return details.',
        );
      }
    }

    if (bookTitle != null && bookTitle.isNotEmpty) {
      return defaultReturnOrder.copyWith(bookTitle: bookTitle);
    }

    return defaultReturnOrder;
  }

  @override
  Future<void> confirmReturn({
    required String rentalId,
    required ReturnMethod method,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to confirm book return.');
    }
  }
}
