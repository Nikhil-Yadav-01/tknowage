import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/notifications/data/repositories/mock_notifications_repository.dart';
import 'package:tknowage/features/notifications/data/repositories/notifications_repository_provider.dart';
import 'package:tknowage/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:tknowage/features/notifications/presentation/notifications_screen.dart';
import 'package:tknowage/features/notifications/presentation/providers/notifications_controller.dart';
import 'package:tknowage/features/notifications/presentation/widgets/notification_card.dart';
import 'package:tknowage/features/notifications/presentation/widgets/notifications_header.dart';
import 'package:tknowage/features/notifications/presentation/widgets/notifications_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedNotificationsRepository extends MockNotificationsRepository {
  final Completer<NotificationsFeedData> completer =
      Completer<NotificationsFeedData>();

  @override
  Future<NotificationsFeedData> getNotifications() => completer.future;
}

class FailingNotificationsRepo extends MockNotificationsRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<NotificationsFeedData> getNotifications() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Network error');
    }
    return super.getNotifications();
  }
}

class _TestNotificationsNavService extends Fake
    implements AppNavigationService {
  int toWalletCalls = 0;
  int toLoginCalls = 0;

  @override
  void toWallet(BuildContext context) {
    toWalletCalls++;
  }

  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {
    toLoginCalls++;
  }
}

Widget createNotificationsTestApp({
  required NotificationsRepository repository,
}) {
  return ProviderScope(
    overrides: [
      notificationsRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const NotificationsScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('NotificationsScreen Widget Tests', () {
    setUp(() {
      LocalStorage.reset();
      RouteGuards.setAuthenticated();
    });

    tearDown(RouteGuards.reset);

    testWidgets('renders loading skeleton while loading', (tester) async {
      final delayed = DelayedNotificationsRepository();
      await tester.pumpWidget(createNotificationsTestApp(repository: delayed));
      await tester.pump();

      expect(find.byType(NotificationsLoadingSkeleton), findsOneWidget);

      delayed.completer.complete(const NotificationsFeedData(items: []));
      await tester.pumpAndSettle();
    });

    testWidgets('filters two rows, marks read & navigates on tap, and marks all read',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestNotificationsNavService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        createNotificationsTestApp(repository: MockNotificationsRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsHeader), findsOneWidget);
      expect(find.byType(NotificationCard), findsNWidgets(6));

      // Row 1 status filter -> Unread (3)
      await tester.tap(find.text('Unread (3)'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationCard), findsNWidgets(3));

      // Row 2 category filter -> Wallet (1)
      await tester.tap(find.widgetWithText(ChoiceChip, 'Wallet'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationCard), findsNWidgets(1));
      expect(find.text('Payout credited to wallet'), findsOneWidget);

      // Tap card -> marks read and navigates to Wallet
      await tester.tap(find.text('Payout credited to wallet'));
      await tester.pumpAndSettle();
      expect(testNav.toWalletCalls, 1);

      // Switch back to All & All Categories, then tap Mark all read
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'All Categories'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('Mark all read'), findsNothing);
    });

    testWidgets('shows quiet dismissible notice when notifications are disabled',
        (tester) async {
      await LocalStorage.setNotificationsEnabled(false);

      await tester.pumpWidget(
        createNotificationsTestApp(repository: MockNotificationsRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MutedNotificationsNotice), findsOneWidget);
      await tester.tap(find.byTooltip('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.byType(MutedNotificationsNotice), findsNothing);
    });

    testWidgets('guest mode shows single login notification card routing to Login',
        (tester) async {
      RouteGuards.setGuest();

      final testNav = _TestNotificationsNavService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        createNotificationsTestApp(repository: MockNotificationsRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotificationsHeader), findsNothing);
      expect(find.byType(NotificationCard), findsOneWidget);
      expect(find.text('Login to access notifications'), findsOneWidget);

      await tester.tap(find.text('Login to access notifications'));
      await tester.pumpAndSettle();
      expect(testNav.toLoginCalls, 1);
    });

    testWidgets('renders error retry and empty state views', (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failing = FailingNotificationsRepo();
      await tester.pumpWidget(createNotificationsTestApp(repository: failing));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      failing.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationCard), findsNWidgets(6));

      await tester.pumpWidget(
        createNotificationsTestApp(
          repository: MockNotificationsRepository(returnEmpty: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyView), findsOneWidget);
    });
  });
}
