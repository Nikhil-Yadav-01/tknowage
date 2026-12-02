import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/wallet_repository.dart';
import 'http_wallet_repository.dart';

/// Riverpod provider exposing the live HTTP [WalletRepository] backed by
/// `https://api.tknowage.in`.
///
/// Rebuilds automatically when [authSessionProvider] changes.
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpWalletRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
  );
});
