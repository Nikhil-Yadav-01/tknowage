import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notifications/data/repositories/notifications_repository_provider.dart';
import '../../features/notifications/presentation/providers/notifications_controller.dart';
import '../../shared/presentation/components/app_snackbar.dart';
import '../navigation/app_navigator.dart';
import '../navigation/app_router.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../utils/app_logger.dart';

const String t9aDefaultNotificationChannelId = 't9a_default_channel';
const String t9aDefaultNotificationChannelName = 'T9A Notifications';
const String t9aDefaultNotificationChannelDesc =
    'Order updates, rental reminders, payouts, and alerts.';

/// Top-level FCM background handler executed in its own isolate.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    AppLogger.info(
      'Background FCM message: ${message.messageId} (${message.notification?.title})',
      tag: 'PUSH',
    );
  } catch (e) {
    AppLogger.warning('Background FCM init skipped: $e', tag: 'PUSH');
  }
}

/// Centralized Firebase Cloud Messaging + Local Notifications service.
///
/// - Registers/unregisters the device FCM token with `/api/Push/*`.
/// - Displays **both** a system status-bar notification (via
///   `flutter_local_notifications`) and an in-app `AppSnackBar` when a push
///   arrives while the app is in the foreground.
/// - Refreshes the in-app Notifications Bell count when a push arrives.
class PushNotificationService {
  final ApiClient _apiClient;
  final void Function()? onNotificationReceived;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  String? _cachedToken;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  PushNotificationService(
    this._apiClient, {
    this.onNotificationReceived,
  });

  bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  String get _platformName =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  /// Safe one-time startup initializer (never crashes tests or unsupported targets).
  Future<void> initialize() async {
    if (_initialized || !_isSupportedPlatform) return;
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await _initLocalNotifications();
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await _fetchTokenSafe();
      if (token != null && token.isNotEmpty) {
        _cachedToken = token;
        AppLogger.info('FCM Token: $token', tag: 'PUSH');
        if (_hasAuthToken) {
          await _sendToken(ApiEndpoints.pushRegisterToken, token);
        }
      }

      _tokenRefreshSub =
          FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _cachedToken = newToken;
        AppLogger.info('FCM Token refreshed: $newToken', tag: 'PUSH');
        if (_hasAuthToken) {
          unawaited(_sendToken(ApiEndpoints.pushRegisterToken, newToken));
        }
      });

      _foregroundSub = FirebaseMessaging.onMessage.listen(_handleForeground);
      _openedAppSub =
          FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpened);

      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        _handleMessageOpened(initial);
      }

      _initialized = true;
    } catch (e) {
      AppLogger.warning('Push notification init skipped: $e', tag: 'PUSH');
    }
  }

  bool get _hasAuthToken => _apiClient.authToken?.trim().isNotEmpty ?? false;

  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (_) => _openNotificationsScreen(),
    );

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          t9aDefaultNotificationChannelId,
          t9aDefaultNotificationChannelName,
          description: t9aDefaultNotificationChannelDesc,
          importance: Importance.high,
        ),
      );
    }
  }

  Future<String?> _fetchTokenSafe() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      AppLogger.warning('Could not read FCM token: $e', tag: 'PUSH');
      return null;
    }
  }

  /// Registers the current FCM token with `POST /api/Push/register-token`.
  Future<void> registerToken({String? tokenOverride}) async {
    if (!_hasAuthToken) return;
    String? token = tokenOverride ?? _cachedToken;
    if ((token == null || token.trim().isEmpty) && _isSupportedPlatform) {
      token = await _fetchTokenSafe();
    }
    if (token == null || token.trim().isEmpty) return;
    _cachedToken = token.trim();
    await _sendToken(ApiEndpoints.pushRegisterToken, _cachedToken!);
  }

  /// Unregisters the current FCM token via `POST /api/Push/unregister-token`.
  Future<void> unregisterToken({String? tokenOverride}) async {
    if (!_hasAuthToken) return;
    final token = (tokenOverride ?? _cachedToken)?.trim() ?? '';
    if (token.isEmpty) return;
    await _sendToken(ApiEndpoints.pushUnregisterToken, token);
  }

  Future<void> _sendToken(String endpoint, String token) async {
    try {
      final result = await _apiClient.post<void>(
        endpoint: endpoint,
        data: {
          'token': token,
          'platform': _platformName,
        },
        unwrapData: false,
        parser: (_) {},
      );
      result.fold(
        onSuccess: (_) => AppLogger.info(
          'Synced FCM token via $endpoint',
          tag: 'PUSH',
        ),
        onFailure: (message, _) => AppLogger.warning(
          'FCM token sync failed ($endpoint): $message',
          tag: 'PUSH',
        ),
      );
    } catch (e) {
      AppLogger.warning('FCM token sync error ($endpoint): $e', tag: 'PUSH');
    }
  }

  Future<void> _handleForeground(RemoteMessage message) async {
    final title = (message.notification?.title ??
            message.data['title'] ??
            'New Notification')
        .toString()
        .trim();
    final body = (message.notification?.body ?? message.data['body'] ?? '')
        .toString()
        .trim();

    onNotificationReceived?.call();

    // 1. System status-bar notification while in foreground.
    try {
      const androidDetails = AndroidNotificationDetails(
        t9aDefaultNotificationChannelId,
        t9aDefaultNotificationChannelName,
        channelDescription: t9aDefaultNotificationChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      );
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      );
      await _localNotifications.show(
        id: message.hashCode & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        ),
      );
    } catch (e) {
      AppLogger.warning('Local notification failed: $e', tag: 'PUSH');
    }

    // 2. In-app AppSnackBar banner with tap action to open Notifications.
    final ctx = AppRouter.rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      AppSnackBar.showInfo(
        ctx,
        title: title,
        message: body.isNotEmpty ? body : 'Tap to view notifications.',
        actionLabel: 'View',
        onAction: _openNotificationsScreen,
      );
    }
  }

  void _handleMessageOpened(RemoteMessage message) {
    onNotificationReceived?.call();
    _openNotificationsScreen();
  }

  void _openNotificationsScreen() {
    final ctx = AppRouter.rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      AppNavigator.toNotifications(ctx);
    }
  }

  void dispose() {
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    _openedAppSub?.cancel();
  }
}

/// Global Riverpod provider for [PushNotificationService].
final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final service = PushNotificationService(
    ref.watch(apiClientProvider),
    onNotificationReceived: () {
      ref.invalidate(notificationsControllerProvider);
      unawaited(
        ref.read(notificationsRepositoryProvider).getUnreadCount().then((c) {
          ref.read(unreadNotificationsCountProvider.notifier).state = c;
        }).catchError((_) {}),
      );
    },
  );
  ref.onDispose(service.dispose);
  return service;
});
