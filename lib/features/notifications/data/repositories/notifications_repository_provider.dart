import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'http_notifications_repository.dart';

/// Single DI binding point for [NotificationsRepository].
final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return HttpNotificationsRepository(
    ref.watch(apiClientProvider),
    isGuestSession: () => ref.read(authSessionProvider).isGuestSession,
  );
});
