import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/cart_repository.dart';
import 'http_cart_repository.dart';

/// Live HTTP provider exposing [CartRepository] connected to `https://api.tknowage.in`.
///
/// Rebuilds automatically when [authSessionProvider] changes.
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpCartRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
  );
});
