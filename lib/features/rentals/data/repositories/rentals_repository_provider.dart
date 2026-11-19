import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/rentals_repository.dart';
import 'mock_rentals_repository.dart';

/// Riverpod provider exposing the [RentalsRepository] contract.
///
/// In tests or different environments, this provider can be easily overridden via:
/// ```dart
/// rentalsRepositoryProvider.overrideWithValue(myMockRepo)
/// ```
final rentalsRepositoryProvider = Provider<RentalsRepository>((ref) {
  return const MockRentalsRepository(
    simulatedDelay: Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
