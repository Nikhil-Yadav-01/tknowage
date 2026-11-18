import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/explore_repository.dart';
import 'mock_explore_repository.dart';

/// Riverpod provider exposing the [ExploreRepository] contract.
///
/// In tests or different environments, this provider can be easily overridden via:
/// ```dart
/// exploreRepositoryProvider.overrideWithValue(myMockRepo)
/// ```
final exploreRepositoryProvider = Provider<ExploreRepository>((ref) {
  return const MockExploreRepository(
    simulatedDelay: Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
