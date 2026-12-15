import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/orders_repository.dart';
import 'http_orders_repository.dart';

/// Dependency-injected provider for [OrdersRepository].
final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpOrdersRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
  );
});
