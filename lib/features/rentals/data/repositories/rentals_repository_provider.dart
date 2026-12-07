import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/rentals_repository.dart';
import 'http_rentals_repository.dart';

/// Riverpod provider exposing the live HTTP [RentalsRepository] backed by
/// `https://api.tknowage.in`.
///
/// Rebuilds automatically when [authSessionProvider] changes.
final rentalsRepositoryProvider = Provider<RentalsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpRentalsRepository(
    apiClient,
    currentUser: () => session.user,
    isGuestSession: () => session.isGuestSession,
  );
});
