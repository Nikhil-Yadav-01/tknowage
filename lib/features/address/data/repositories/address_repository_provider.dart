import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/address_repository.dart';
import 'mock_address_repository.dart';

/// Riverpod provider exposing the [AddressRepository] contract.
final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return MockAddressRepository(
    simulatedDelay: const Duration(milliseconds: 800),
    scenario: MockScenario.randomSimulation,
  );
});
