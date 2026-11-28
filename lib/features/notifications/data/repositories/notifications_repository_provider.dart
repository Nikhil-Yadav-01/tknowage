import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/notifications_repository.dart';
import 'mock_notifications_repository.dart';

/// Single DI binding point for [NotificationsRepository].
///
/// Swap [MockNotificationsRepository] here once backend `/api/Notifications`
/// endpoints are deployed — controllers and screens require no changes.
final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return MockNotificationsRepository(
    simulatedDelay: const Duration(milliseconds: 450),
    scenario: MockScenario.normal,
  );
});
