import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/orders/data/repositories/mock_orders_repository.dart';
import 'package:tknowage/features/orders/data/repositories/orders_repository_provider.dart';
import 'package:tknowage/features/orders/domain/models/user_order.dart';
import 'package:tknowage/features/orders/domain/repositories/orders_repository.dart';
import 'package:tknowage/features/orders/presentation/my_orders_screen.dart';
import 'package:tknowage/features/rentals/presentation/widgets/rental_loading_skeleton.dart';

class _DelayedOrdersRepo extends MockOrdersRepository {
  final Completer<UserOrdersFeedData> completer = Completer<UserOrdersFeedData>();

  @override
  Future<UserOrdersFeedData> getMyOrders({String? filter, String? query}) =>
      completer.future;
}

class _SpyOrdersNav extends Fake implements AppNavigationService {
  int? bookDetailsListingId;
  String? activeRentalId;
  int membershipCalls = 0;

  @override
  void pop<T extends Object?>(BuildContext context, [T? result]) {
    Navigator.of(context).pop(result);
  }

  @override
  void toBookDetails(
    BuildContext context, {
    required int listingId,
    required String bookTitle,
    required String author,
    double? buyPrice,
    double? rentPrice,
    String? coverImageUrl,
    int? listingTypeId,
    String? condition,
    double? securityMoney,
  }) {
    bookDetailsListingId = listingId;
  }

  @override
  void toActiveRentalDetails(BuildContext context, {required String rentalId}) {
    activeRentalId = rentalId;
  }

  @override
  void toMembershipPlans(BuildContext context) {
    membershipCalls++;
  }
}

void main() {
  Widget buildScreen(OrdersRepository repo) {
    return ProviderScope(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const MyOrdersScreen(),
      ),
    );
  }

  group('MyOrdersScreen Widget Tests', () {
    testWidgets('shows loading shimmer then renders all combined order types',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _DelayedOrdersRepo();
      await tester.pumpWidget(buildScreen(repo));
      await tester.pump();

      expect(find.byType(RentalLoadingSkeleton), findsOneWidget);

      repo.completer.complete(
        UserOrdersFeedData(orders: MockOrdersRepository.defaultOrders),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clean Code'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Scholar Monthly Plan'), findsOneWidget);
      expect(find.text('Design Patterns'), findsOneWidget);
    });

    testWidgets('renders error state when loading fails', (tester) async {
      await tester.pumpWidget(buildScreen(MockOrdersRepository(shouldThrow: true)));
      await tester.pumpAndSettle();

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.textContaining('Unable to load orders'), findsOneWidget);
    });

    testWidgets('filter chips and search bar filter purchases, rentals, memberships, and cancelled orders',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildScreen(MockOrdersRepository()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Memberships'));
      await tester.pumpAndSettle();
      expect(find.text('Scholar Monthly Plan'), findsOneWidget);
      expect(find.text('Clean Code'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Cancelled'));
      await tester.pumpAndSettle();
      expect(find.text('Design Patterns'), findsOneWidget);
      expect(find.text('Scholar Monthly Plan'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'ORD-2026-1002');
      await tester.pumpAndSettle();
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Clean Code'), findsNothing);
    });

    testWidgets('tapping order opens details sheet and routes to target screen',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prevNav = AppNavigator.service;
      final spyNav = _SpyOrdersNav();
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(buildScreen(MockOrdersRepository()));
      await tester.pumpAndSettle();

      // Open Purchase order and navigate to Book Details.
      await tester.tap(find.text('Clean Code'));
      await tester.pumpAndSettle();
      expect(find.text('Order #ORD-2026-1001'), findsOneWidget);

      await tester.tap(find.widgetWithText(ListTile, 'Clean Code'));
      await tester.pumpAndSettle();
      expect(spyNav.bookDetailsListingId, 101);

      // Open Rental order and navigate to Active Rental Details.
      await tester.tap(find.text('Atomic Habits'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Atomic Habits'));
      await tester.pumpAndSettle();
      expect(spyNav.activeRentalId, 'ORD-2026-1002');
    });

    testWidgets(
      'renders aggregate headline, joined book titles, and count badge for multi-book orders',
      (tester) async {
        final delayedRepo = _DelayedOrdersRepo();

        await tester.pumpWidget(buildScreen(delayedRepo));
        delayedRepo.completer.complete(
          UserOrdersFeedData(
            orders: [
              UserOrder(
                id: 'ORD-MULTI-1',
                orderNo: 'ORD-MULTI-1',
                category: OrderCategory.mixed,
                statusLabel: 'Confirmed',
                lifecycleBucket: OrderLifecycleBucket.active,
                createdAt: DateTime(2026, 12, 14),
                totalAmount: 1200,
                paymentMode: 'Online',
                items: const [
                  UserOrderLineItem(
                    listingId: 1,
                    title: 'Atomic Habits',
                    subtitle: 'James Clear',
                    quantity: 2,
                    subtotal: 600,
                  ),
                  UserOrderLineItem(
                    listingId: 2,
                    title: 'Clean Code',
                    subtitle: 'Robert C. Martin',
                    isRental: true,
                    rentalDays: 15,
                    quantity: 1,
                    subtotal: 600,
                  ),
                ],
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2 Books (Buy & Rent) • 3 items'), findsOneWidget);
        expect(find.text('Atomic Habits, Clean Code'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
      },
    );
  });
}
