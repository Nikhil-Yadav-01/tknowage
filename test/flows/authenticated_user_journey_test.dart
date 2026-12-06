import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/address/presentation/saved_addresses_screen.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/login_screen.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/wallet_screen.dart';

void main() {
  setUp(() {
    RouteGuards.setAuthenticated(
      const AuthUser(
        id: 'user_42',
        name: 'Sarah Connor',
        email: 'sarah@example.com',
        phoneNumber: '9999988888',
        isPhoneVerified: true,
        isKycVerified: true,
      ),
    );
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets(
      'E2E Authenticated Journey: User accesses protected profile, wallet payouts, addresses, and login redirect',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(simulatedDelay: Duration.zero),
          ),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext context = tester.element(find.byType(MaterialApp));

    // 1. Authenticated user can directly access /profile
    AppNavigator.toProfile(context);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);

    // 2. Authenticated user can directly access /wallet
    final profileContext = tester.element(find.byType(ProfileScreen));
    AppNavigator.toWallet(profileContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WalletScreen), findsOneWidget);

    // 3. Authenticated user can directly access /address/saved
    final walletContext = tester.element(find.byType(WalletScreen));
    AppNavigator.toSavedAddresses(walletContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SavedAddressesScreen), findsOneWidget);

    // 5. Authenticated user navigating to /login is automatically redirected to /home
    final addressContext = tester.element(find.byType(SavedAddressesScreen));
    AppNavigator.toLogin(addressContext, clearStack: false);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    // 6. User logs out -> session becomes guest
    RouteGuards.setGuest();
    await tester.pump(const Duration(milliseconds: 200));

    // 7. Former user now accessing /profile is redirected to /login
    final homeContext = tester.element(find.byType(HomeScreen));
    AppNavigator.toProfile(homeContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
