import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/bank_setup_content.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/bank_setup_screen.dart';
import 'package:tknowage/features/wallet/presentation/widgets/bank_setup_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedBankSetupRepository extends MockWalletRepository {
  final Completer<BankSetupContent> completer = Completer<BankSetupContent>();

  @override
  Future<BankSetupContent> getBankSetupContent() => completer.future;
}

class FailingBankSetupRepository extends MockWalletRepository {
  bool shouldSucceed = false;

  @override
  Future<BankSetupContent> getBankSetupContent() async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load bank setup.');
    }
    return super.getBankSetupContent();
  }
}

class TestBankSetupNavigationService extends Fake
    implements AppNavigationService {
  bool didNavigateToBankDetails = false;

  @override
  void toBankDetails(BuildContext context) {
    didNavigateToBankDetails = true;
  }
}

Widget createBankSetupScreenTestApp({
  required WalletRepository repository,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: BankSetupScreen(),
      ),
    ),
  );
}

void main() {
  setUpAll(() => HttpOverrides.global = null);

  group('BankSetupScreen Widget Tests', () {
    testWidgets('renders loading skeleton while bank setup content is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedBankSetupRepository();

      await tester.pumpWidget(
        createBankSetupScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(BankSetupLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(const BankSetupContent());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(BankSetupLoadingSkeleton), findsNothing);
      expect(
        find.text('Receive Your Book Earnings Automatically'),
        findsOneWidget,
      );
    });

    testWidgets(
        'renders full bank setup layout and benefit cards on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankSetupScreenTestApp(repository: repo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Receive Your Book Earnings Automatically'),
        findsOneWidget,
      );
      expect(find.text('Instant Withdrawals'), findsOneWidget);
      expect(find.text('Bank-Grade Protection'), findsOneWidget);
      expect(find.text('Setup Bank Account'), findsOneWidget);
      expect(
        find.text('By continuing, you agree to our Financial Terms'),
        findsOneWidget,
      );
    });

    testWidgets('taps Setup Bank Account and navigates to bank details',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final originalService = AppNavigator.service;
      final testNav = TestBankSetupNavigationService();
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = originalService);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankSetupScreenTestApp(repository: repo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final setupButton = find.text('Setup Bank Account');
      expect(setupButton, findsOneWidget);

      await tester.tap(setupButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(testNav.didNavigateToBankDetails, true);
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingBankSetupRepository();

      await tester.pumpWidget(
        createBankSetupScreenTestApp(repository: failingRepo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load bank setup.'), findsOneWidget);

      failingRepo.shouldSucceed = true;
      final retryButton = find.text('Try Again');
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsNothing);
      expect(
        find.text('Receive Your Book Earnings Automatically'),
        findsOneWidget,
      );
    });
  });
}
