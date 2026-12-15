import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/checkout_repository.dart';
import 'http_checkout_repository.dart';

/// Live Riverpod provider for [CheckoutRepository] backed by `https://api.tknowage.in`.
final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpCheckoutRepository(
    apiClient,
    currentUser: () => session.user,
    isGuestSession: () => session.isGuestSession,
  );
});
