import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/navigation/app_router.dart';
import '../core/notifications/push_notification_service.dart';
import '../core/storage/app_preferences_provider.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/providers/auth_session_provider.dart';
import '../features/notifications/data/repositories/notifications_repository_provider.dart';
import '../features/notifications/presentation/providers/notifications_controller.dart';

class T9AApp extends ConsumerStatefulWidget {
  const T9AApp({super.key});

  @override
  ConsumerState<T9AApp> createState() => _T9AAppState();
}

class _T9AAppState extends ConsumerState<T9AApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      unawaited(ref.read(pushNotificationServiceProvider).initialize());
      if (ref.read(authSessionProvider).isAuthenticated) {
        unawaited(_refreshUnreadCount());
      }
    });
  }

  Future<void> _refreshUnreadCount() async {
    try {
      final count =
          await ref.read(notificationsRepositoryProvider).getUnreadCount();
      if (!mounted) return;
      ref.read(unreadNotificationsCountProvider.notifier).state = count;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.darkModeEnabled),
    );

    return MaterialApp.router(
      title: 'T9A',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: AppRouter.router,
    );
  }
}
