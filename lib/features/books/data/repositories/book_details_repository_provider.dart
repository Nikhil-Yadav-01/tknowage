import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/book_details_repository.dart';
import 'mock_book_details_repository.dart';

/// Provider for [BookDetailsRepository]. Defaults to [MockBookDetailsRepository].
final bookDetailsRepositoryProvider = Provider<BookDetailsRepository>((ref) {
  return MockBookDetailsRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
