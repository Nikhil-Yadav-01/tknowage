import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/cart_repository.dart';
import 'mock_cart_repository.dart';

/// Provider for [CartRepository]. Defaults to [MockCartRepository] in development.
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return MockCartRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
