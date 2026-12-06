import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/profile_repository.dart';
import 'http_profile_repository.dart';

/// Riverpod provider exposing the live HTTP [ProfileRepository] connected to
/// `https://api.tknowage.in`.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final session = ref.watch(authSessionProvider);

  return HttpProfileRepository(
    apiClient,
    currentUser: () => session.user,
    isGuestSession: () => session.isGuestSession,
  );
});
