import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/books/presentation/book_checkout_screen.dart';
import 'package:tknowage/features/books/presentation/book_details_screen.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';

void main() {
  setUp(() {
    RouteGuards.setGuest();
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets(
      'E2E Guest Conversion Journey: Guest browses book, triggers checkout, redirects to login, authenticates, and completes checkout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: T9AApp()));
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext rootContext = tester.element(find.byType(MaterialApp));

    // Step 1: Guest opens Home feed
    AppNavigator.toHome(rootContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScreen), findsOneWidget);

    // Step 2: Guest navigates to Book Details
    final homeContext = tester.element(find.byType(HomeScreen));
    AppNavigator.toBookDetails(
      homeContext,
      listingId: 101,
      bookTitle: 'Atomic Habits',
      author: 'James Clear',
      buyPrice: 349,
      rentPrice: 15,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BookDetailsScreen), findsOneWidget);

    // Step 3: Guest attempts to navigate to Checkout (protected route)
    final bookContext = tester.element(find.byType(BookDetailsScreen));
    AppNavigator.toBookCheckout(
      bookContext,
      bookTitle: 'Atomic Habits',
      total: 349,
      isRental: false,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Step 4: Route guard intercepts unauthenticated checkout and redirects to LoginScreen
    expect(find.byType(BookCheckoutScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);

    // Step 5: User authenticates (e.g. completes login/OTP verification)
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'u_101',
        name: 'John Doe',
        email: 'john@example.com',
        phoneNumber: '9876543210',
        token: 'auth_jwt_token',
        isPhoneVerified: true,
        isKycVerified: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // Step 6: Now authenticated, user navigates to Checkout
    final loginContext = tester.element(find.byType(LoginScreen));
    AppNavigator.toBookCheckout(
      loginContext,
      bookTitle: 'Atomic Habits',
      total: 349,
      isRental: false,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Step 7: Checkout screen renders successfully for authenticated user
    expect(find.byType(BookCheckoutScreen), findsOneWidget);
  });
}
