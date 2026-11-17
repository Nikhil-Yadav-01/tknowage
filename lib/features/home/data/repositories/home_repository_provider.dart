import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/home_repository.dart';
import 'mock_home_repository.dart';

/// Riverpod provider for accessing [HomeRepository].
///
/// Can easily be overridden in tests via `container.overrideWithValue(...)`
/// or swapped for an HTTP implementation in Phase 6.
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return MockHomeRepository(
    latency: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
