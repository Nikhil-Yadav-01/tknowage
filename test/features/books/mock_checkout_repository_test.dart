import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';

void main() {
  group('MockCheckoutRepository Tests', () {
    test('placeOrder creates valid confirmed order', () async {
      final repo = MockCheckoutRepository();
      final order = await repo.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 105.0,
        isRental: true,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker Street',
      );

      expect(order.orderId.startsWith('T9A-'), true);
      expect(order.bookTitle, 'Atomic Habits');
      expect(order.total, 105.0);
      expect(order.isRental, true);
      expect(order.fullName, 'Jane Doe');
      expect(order.mobile, '9876543210');
      expect(order.deliveryAddress, '123 Baker Street');
      expect(order.status, 'Confirmed');
    });

    test('getLastOrder returns the most recently placed order', () async {
      final repo = MockCheckoutRepository();
      expect(await repo.getLastOrder(), isNull);

      final placed = await repo.placeOrder(
        bookTitle: 'Deep Work',
        total: 450.0,
        isRental: false,
        fullName: 'John Smith',
        mobile: '9123456789',
        deliveryAddress: '456 Tech Park',
      );

      final last = await repo.getLastOrder();
      expect(last, isNotNull);
      expect(last!.orderId, placed.orderId);
      expect(last.bookTitle, 'Deep Work');
    });

    test('throws ServerFailure when shouldThrow or forceError is set', () async {
      final repo = MockCheckoutRepository(shouldThrow: true);

      expect(
        () => repo.placeOrder(
          bookTitle: 'Test',
          total: 100,
          isRental: false,
          fullName: 'Test',
          mobile: '123',
          deliveryAddress: 'Test',
        ),
        throwsA(isA<ServerFailure>()),
      );
      expect(() => repo.getLastOrder(), throwsA(isA<ServerFailure>()));

      final forcedRepo = MockCheckoutRepository(scenario: MockScenario.forceError);
      expect(
        () => forcedRepo.placeOrder(
          bookTitle: 'Test',
          total: 100,
          isRental: false,
          fullName: 'Test',
          mobile: '123',
          deliveryAddress: 'Test',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
