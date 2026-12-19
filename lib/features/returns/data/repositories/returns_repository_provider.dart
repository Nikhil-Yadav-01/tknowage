import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/returns_repository.dart';
import 'http_returns_repository.dart';

/// Live HTTP [ReturnsRepository] provider backed by `https://api.tknowage.in`.
final returnsRepositoryProvider = Provider<ReturnsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);
  return HttpReturnsRepository(
    apiClient,
    isGuestSession: () => session.isGuestSession,
  );
});
