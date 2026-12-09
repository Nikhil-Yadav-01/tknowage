import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/order_verification_service.dart';
import 'http_order_verification_service.dart';

/// Riverpod provider exposing the live [OrderVerificationService] backed by
/// `https://api.tknowage.in`.
final orderVerificationServiceProvider = Provider<OrderVerificationService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpOrderVerificationService(
    apiClient,
    currentUser: () => session.user,
    isGuestSession: () => session.isGuestSession,
  );
});
