import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/razorpay_gateway_service.dart';
import '../../domain/repositories/razorpay_repository.dart';
import '../services/razorpay_gateway_factory.dart';
import 'http_razorpay_repository.dart';

/// Live Riverpod provider for [RazorpayRepository] wired to `https://api.tknowage.in`.
final razorpayRepositoryProvider = Provider<RazorpayRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpRazorpayRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
  );
});

/// Platform-aware [RazorpayGatewayService] (`razorpay_flutter` on mobile,
/// Checkout.js on Web).
final razorpayGatewayProvider = Provider<RazorpayGatewayService>(
  (ref) => createPlatformRazorpayGateway(),
);
