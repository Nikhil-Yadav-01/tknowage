import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/returns/data/repositories/mock_returns_repository.dart';
import 'package:tknowage/features/returns/domain/models/return_method.dart';

void main() {
  group('MockReturnsRepository Tests', () {
    test('getReturnOrderDetails returns default return order', () async {
      const repo = MockReturnsRepository();
      final order = await repo.getReturnOrderDetails();

      expect(order.bookTitle, 'The Midnight Library');
      expect(order.author, 'Matt Haig');
      expect(order.dueText, 'Due in 2 days');
      expect(order.selectedMethod, ReturnMethod.cafeDrop);
      expect(order.partnerCafeName, 'Blue Bottle, Soho');
      expect(order.rewardPointsEarned, 50);
      expect(order.rewardTreeCount, 1);
    });

    test('getReturnOrderDetails matches custom book title', () async {
      const repo = MockReturnsRepository();
      final order = await repo.getReturnOrderDetails(
        bookTitle: 'Atomic Habits',
      );

      expect(order.bookTitle, 'Atomic Habits');
    });

    test('getReturnOrderDetails throws ServerFailure on forceError', () async {
      const errorRepo = MockReturnsRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.getReturnOrderDetails(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getReturnOrderDetails returns empty order on forceEmpty', () async {
      const emptyRepo = MockReturnsRepository(
        scenario: MockScenario.forceEmpty,
      );
      final order = await emptyRepo.getReturnOrderDetails();
      expect(order.isEmpty, isTrue);
    });

    test('confirmReturn completes successfully and throws on forceError',
        () async {
      const repo = MockReturnsRepository();
      await expectLater(
        repo.confirmReturn(
          rentalId: 'rental-1',
          method: ReturnMethod.homePickup,
        ),
        completes,
      );

      const errorRepo = MockReturnsRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.confirmReturn(
          rentalId: 'rental-1',
          method: ReturnMethod.homePickup,
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
