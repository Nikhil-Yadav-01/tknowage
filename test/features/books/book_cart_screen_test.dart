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
import 'package:tknowage/shared/presentation/components/custom_button.dart';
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

    testWidgets('renders full cart content with items and no order summary card',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Review Your Books'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Order Summary'), findsNothing);
      expect(find.text('FREE'), findsNothing);
      expect(find.text('Proceed to Checkout'), findsOneWidget);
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
      expect(find.text('₹105'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, '14d'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Rental • 14 days'), findsOneWidget);
      expect(find.text('₹210'), findsOneWidget);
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

    testWidgets('blocks Proceed to Checkout for pending KYC user with verification dialog on rental cart',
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

    testWidgets('allows pending KYC user to proceed on buy-only cart without KYC banner',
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
              price: 299.0,
              isRental: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KYC Approval Pending'), findsNothing);
      final checkoutBtn = tester.widget<CustomButton>(
        find.byWidgetPredicate(
          (w) =>
              w is CustomButton &&
              w.text.startsWith('Proceed to Checkout'),
        ),
      );
      expect(checkoutBtn.isEnabled, true);
      expect(checkoutBtn.onPressed, isNotNull);
    });

    testWidgets(
        'blocks checkout when any cart item is out of stock and unblocks once removed',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockCartRepository(
        initialItems: const [
          CartItem(
            id: 'in-stock-1',
            listingId: 101,
            bookId: 'b-101',
            title: 'Clean Code',
            author: 'Robert Martin',
            unitPrice: 350.0,
            quantity: 1,
            stockQuantity: 4,
          ),
          CartItem(
            id: 'oos-1',
            listingId: 102,
            bookId: 'b-102',
            title: 'Rare Manuscript',
            author: 'A. Author',
            unitPrice: 500.0,
            quantity: 1,
            stockQuantity: 0,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cartRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookCartScreen(
              bookTitle: '',
              price: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Out of Stock'), findsOneWidget);
      expect(find.text('Some items are out of stock'), findsOneWidget);

      final checkoutBtnFinder = find.byWidgetPredicate(
        (w) =>
            w is CustomButton &&
            w.text.startsWith('Proceed to Checkout'),
      );
      final blockedButton = tester.widget<CustomButton>(checkoutBtnFinder);
      expect(blockedButton.isEnabled, false);
      expect(blockedButton.onPressed, isNull);

      // Remove the out-of-stock item (second close icon).
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      expect(find.text('Some items are out of stock'), findsNothing);
      final enabledButton = tester.widget<CustomButton>(checkoutBtnFinder);
      expect(enabledButton.isEnabled, true);
      expect(enabledButton.onPressed, isNotNull);
    });

    testWidgets(
        'blocks checkout when cart quantity exceeds available stock and unblocks when reduced',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockCartRepository(
        initialItems: const [
          CartItem(
            id: 'low-stock-1',
            listingId: 105,
            bookId: 'b-105',
            title: 'Design Patterns',
            author: 'GoF',
            unitPrice: 400.0,
            quantity: 3,
            stockQuantity: 2,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cartRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookCartScreen(
              bookTitle: '',
              price: 0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Only 2 left in stock'), findsOneWidget);
      expect(find.text('Insufficient stock available'), findsOneWidget);

      final checkoutBtnFinder = find.byWidgetPredicate(
        (w) =>
            w is CustomButton &&
            w.text.startsWith('Proceed to Checkout'),
      );
      expect(tester.widget<CustomButton>(checkoutBtnFinder).isEnabled, false);

      // Decrement quantity from 3 -> 2.
      await tester.tap(find.byIcon(Icons.remove_circle_outline));
      await tester.pumpAndSettle();

      expect(find.text('Insufficient stock available'), findsNothing);
      expect(tester.widget<CustomButton>(checkoutBtnFinder).isEnabled, true);
    });

    testWidgets(
        'rapidly tapping + button ignores concurrent taps and does not optimistically over-increment when stock rejects',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final updateCompleter = Completer<CartFeedData>();
      final repo = _DelayedUpdateCartRepository(
        items: const [
          CartItem(
            id: 'item-race-1',
            listingId: 109,
            bookId: 'b-109',
            title: 'Concurrency Book',
            author: 'A. Author',
            unitPrice: 200.0,
            quantity: 1,
            stockQuantity: 2,
          ),
        ],
        updateCompleter: updateCompleter,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cartRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const BookCartScreen(bookTitle: '', price: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Rapid double-tap on + while update is still in flight.
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pump();
      // Quantity must remain '1' before server validation resolves, never '2'.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsNothing);

      await tester.tap(find.byIcon(Icons.add_circle_outline), warnIfMissed: false);
      await tester.pump();

      // Only 1 repository update should have been fired.
      expect(repo.updateCalls, 1);

      // Simulate server stock changed to 1 in the meantime -> rejects update.
      updateCompleter.completeError(
        const ValidationFailure('Only 1 copy available in stock.'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Only 1 copy available in stock.'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsNothing);
    });
  });
}

class _DelayedUpdateCartRepository extends MockCartRepository {
  final Completer<CartFeedData> updateCompleter;
  int updateCalls = 0;

  _DelayedUpdateCartRepository({
    required List<CartItem> items,
    required this.updateCompleter,
  }) : super(initialItems: items);

  @override
  Future<CartFeedData> updateQuantity(String itemId, int quantity) {
    updateCalls++;
    return updateCompleter.future;
  }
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
