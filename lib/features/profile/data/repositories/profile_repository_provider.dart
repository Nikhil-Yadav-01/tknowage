import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/profile_repository.dart';
import 'mock_profile_repository.dart';

/// Riverpod provider exposing the [ProfileRepository] contract.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return MockProfileRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
