import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/returns_repository.dart';
import 'mock_returns_repository.dart';

/// Provider exposing the Returns repository instance.
final returnsRepositoryProvider = Provider<ReturnsRepository>((ref) {
  return const MockReturnsRepository(
    scenario: MockScenario.randomSimulation,
    simulatedDelay: Duration(milliseconds: 900),
  );
});
