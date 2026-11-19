import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/payout_methods_data.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/payout_methods_screen.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_method_tile.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payout_methods_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedPayoutMethodsRepository extends MockWalletRepository {
  final Completer<PayoutMethodsData> completer = Completer<PayoutMethodsData>();

  @override
  Future<PayoutMethodsData> getPayoutMethods({
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) =>
      completer.future;
}

class FailingPayoutMethodsRepository extends MockWalletRepository {
  bool shouldSucceed = false;

  @override
  Future<PayoutMethodsData> getPayoutMethods({
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load payout methods.');
    }
    return super.getPayoutMethods(
      initialBank: initialBank,
      initialUpi: initialUpi,
      defaultToUpi: defaultToUpi,
    );
  }
}

Widget createPayoutMethodsScreenTestApp({
  required WalletRepository repository,
  PayoutMethodItem? initialBank,
  String? initialUpi,
  bool defaultToUpi = false,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: PayoutMethodsScreen(
          initialBank: initialBank,
          initialUpi: initialUpi,
          defaultToUpi: defaultToUpi,
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => HttpOverrides.global = null);

  group('PayoutMethodsScreen Widget Tests', () {
    testWidgets('renders loading skeleton while payout methods are loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedPayoutMethodsRepository();

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(PayoutMethodsLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const PayoutMethodsData(
          methods: [
            PayoutMethodItem(
              id: 'm1',
              title: 'HDFC Bank •••• 4242',
              subtitle: 'Checking account',
              isBank: true,
              isPrimary: true,
            ),
          ],
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(PayoutMethodsLoadingSkeleton), findsNothing);
      expect(find.text('HDFC Bank •••• 4242'), findsOneWidget);
    });

    testWidgets('renders full payout methods layout on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payout Methods'), findsOneWidget);
      expect(find.byType(PayoutMethodTile), findsNWidgets(2));
      expect(find.text('HDFC Bank •••• 4242'), findsOneWidget);
      expect(find.text('alex@okaxis'), findsOneWidget);
      expect(find.text('ADD ANOTHER ACCOUNT'), findsOneWidget);
      expect(find.text('Payout Schedule'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('renders empty view when there are no payout methods',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockWalletRepository(scenario: MockScenario.forceEmpty);

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: emptyRepo),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No payout methods yet. Add a bank account to get started.'),
        findsOneWidget,
      );
    });

    testWidgets('sets method as primary via bottom sheet', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      // Tap menu on the second tile (alex@okaxis)
      final moreButtons = find.byIcon(Icons.more_vert);
      expect(moreButtons, findsNWidgets(2));

      await tester.tap(moreButtons.at(1));
      await tester.pumpAndSettle();

      expect(find.text('Set as Primary'), findsOneWidget);
      await tester.tap(find.text('Set as Primary'));
      await tester.pumpAndSettle();

      expect(
        find.text('alex@okaxis set as primary payout method'),
        findsOneWidget,
      );
    });

    testWidgets('removes method via bottom sheet and displays feedback snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final moreButtons = find.byIcon(Icons.more_vert);
      await tester.tap(moreButtons.at(0));
      await tester.pumpAndSettle();

      expect(find.text('Remove Method'), findsOneWidget);
      await tester.tap(find.text('Remove Method'));
      await tester.pumpAndSettle();

      expect(
        find.text('HDFC Bank •••• 4242 removed from payout methods'),
        findsOneWidget,
      );
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingPayoutMethodsRepository();

      await tester.pumpWidget(
        createPayoutMethodsScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load payout methods.'), findsOneWidget);

      failingRepo.shouldSucceed = true;
      final retryButton = find.text('Try Again');
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('Payout Methods'), findsOneWidget);
    });
  });
}
