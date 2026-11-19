import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/checkout_repository.dart';
import 'mock_checkout_repository.dart';

/// Riverpod provider for [CheckoutRepository].
final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return MockCheckoutRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
