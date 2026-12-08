import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/cart_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_cart_repository.dart';
import 'package:tknowage/features/books/domain/models/cart_feed_data.dart';
import 'package:tknowage/features/books/domain/models/cart_item.dart';
import 'package:tknowage/features/books/domain/repositories/cart_repository.dart';
import 'package:tknowage/features/books/presentation/book_cart_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/cart_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';

class LoadingCartRepository implements CartRepository {
  final Completer<CartFeedData> completer;
  LoadingCartRepository(this.completer);

  @override
  Future<CartFeedData> getCart({
    String? initialTitle,
    double? initialPrice,
    bool? isRental,
    String? author,
  }) =>
      completer.future;

  @override
  Future<CartFeedData> updateQuantity(String itemId, int quantity) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> updateRentalDays(String itemId, int rentalDays) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> removeItem(String itemId) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> clearCart() async => const CartFeedData();
}

class RecoverableCartRepository implements CartRepository {
  bool shouldThrow = true;

  @override
  Future<CartFeedData> getCart({
    String? initialTitle,
    double? initialPrice,
    bool? isRental,
    String? author,
  }) async {
    if (shouldThrow) {
      throw const ServerFailure('Connection timeout');
    }
    return const CartFeedData(
      items: [
        CartItem(
          id: 'item-1',
          bookId: 'book-1',
          title: 'Atomic Habits',
          author: 'James Clear',
          unitPrice: 15.0,
          quantity: 1,
          rentalDays: 7,
          isRental: true,
        ),
      ],
    );
  }

  @override
  Future<CartFeedData> updateQuantity(String itemId, int quantity) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> updateRentalDays(String itemId, int rentalDays) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> removeItem(String itemId) async =>
      const CartFeedData();

  @override
  Future<CartFeedData> clearCart() async => const CartFeedData();
}

void main() {
  Widget buildTestableScreen({
    CartRepository? repository,
  }) {
    return ProviderScope(
      overrides: [
        cartRepositoryProvider.overrideWithValue(
          repository ?? MockCartRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const BookCartScreen(
          bookTitle: 'Atomic Habits',
          price: 15.0,
          isRental: true,
        ),
      ),
    );
  }

  group('BookCartScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<CartFeedData>();
      final loadingRepo = LoadingCartRepository(completer);

      await tester.pumpWidget(buildTestableScreen(repository: loadingRepo));
      await tester.pump();

      expect(find.byType(CartLoadingSkeleton), findsOneWidget);

      completer.complete(const CartFeedData(items: []));
      await tester.pumpAndSettle();
    });

    testWidgets('renders full cart content with items and order summary',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Review Your Books'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Order Summary'), findsOneWidget);
      expect(find.text('Proceed to Checkout (₹105)'), findsOneWidget);
    });

    testWidgets('tapping increment button updates quantity', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('1'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('tapping rental duration chip updates rental days and total',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Rental Days:'), findsOneWidget);
      expect(find.text('Rental • 7 days'), findsOneWidget);
      expect(find.text('Proceed to Checkout (₹105)'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, '14d'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Rental • 14 days'), findsOneWidget);
      expect(find.text('Proceed to Checkout (₹210)'), findsOneWidget);
    });

    testWidgets('tapping remove button removes item and shows snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('renders error view on failure, and recovers when Try Again tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = RecoverableCartRepository();

      await tester.pumpWidget(buildTestableScreen(repository: repo));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Try Again'), findsOneWidget);

      repo.shouldThrow = false;
      await tester.tap(find.text('Try Again'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Atomic Habits'), findsOneWidget);
    });

    testWidgets('renders empty view when cart is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockCartRepository(returnEmpty: true);

      await tester.pumpWidget(buildTestableScreen(repository: emptyRepo));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('Your Cart is Empty'), findsOneWidget);
    });

    testWidgets('blocks Proceed to Checkout for pending KYC user with verification dialog',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionProvider.overrideWith(_PendingSessionNotifier.new),
            cartRepositoryProvider.overrideWithValue(MockCartRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookCartScreen(
              bookTitle: 'Atomic Habits',
              price: 15.0,
              isRental: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KYC Approval Pending'), findsOneWidget);

      await tester.tap(find.textContaining('Proceed to Checkout'));
      await tester.pumpAndSettle();

      expect(find.text('View KYC Status'), findsWidgets);
    });
  });
}

class _PendingSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_pending',
          name: 'Pending User',
          email: 'pending@example.com',
          phoneNumber: '9455366424',
          token: 'jwt_pending',
          isPhoneVerified: true,
          isKycVerified: false,
          verificationProgress: VerificationProgress(
            isPhoneVerified: true,
            isAadhaarCompleted: true,
            isBankDetailsAdded: true,
            serverKycStatus: ServerKycStatus.pending,
            kycRemark: 'Un-Approved',
          ),
        ),
        isGuest: false,
      );
}
