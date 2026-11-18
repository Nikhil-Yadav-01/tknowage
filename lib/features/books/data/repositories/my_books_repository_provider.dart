import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/my_books_repository.dart';
import 'mock_my_books_repository.dart';

/// Riverpod provider exposing the [MyBooksRepository] contract.
final myBooksRepositoryProvider = Provider<MyBooksRepository>((ref) {
  return MockMyBooksRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
