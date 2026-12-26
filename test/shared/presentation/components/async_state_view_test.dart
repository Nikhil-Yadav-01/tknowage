import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/shared/presentation/components/async_state_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';
import 'package:tknowage/shared/presentation/components/loading_indicator.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  group('AsyncStateView loading & retry transitions', () {
    testWidgets('renders custom loading widget on initial AsyncLoading',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          AsyncStateView<String>(
            value: const AsyncLoading<String>(),
            loading: const Text('Custom Skeleton'),
            builder: (data) => Text(data),
          ),
        ),
      );

      expect(find.text('Custom Skeleton'), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets('falls back to LoadingIndicator when loading widget is omitted',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          AsyncStateView<String>(
            value: const AsyncLoading<String>(),
            builder: (data) => Text(data),
          ),
        ),
      );

      expect(find.byType(LoadingIndicator), findsOneWidget);
    });

    testWidgets(
      'switches from ErrorView to custom loading view when retrying with copyWithPrevious(previousError)',
      (tester) async {
        const previousError = AsyncError<String>(
          NetworkFailure('No internet connection.'),
          StackTrace.empty,
        );
        // Simulate HomeController / ExploreController / OrdersController / invalidateSelf
        final retrying =
            const AsyncLoading<String>().copyWithPrevious(previousError);
        var retryCalls = 0;

        await tester.pumpWidget(
          wrap(
            AsyncStateView<String>(
              value: previousError,
              loading: const Text('Home Skeleton'),
              onRetry: () async => retryCalls++,
              builder: (data) => Text(data),
            ),
          ),
        );

        expect(find.byType(ErrorView), findsOneWidget);
        expect(find.text('You are currently offline'), findsOneWidget);
        expect(find.text('Try Again'), findsOneWidget);
        expect(find.text('Read Downloaded Books'), findsOneWidget);

        await tester.tap(find.text('Try Again'));
        await tester.pump();
        expect(retryCalls, 1);

        // Emit retrying state carrying the previous error
        await tester.pumpWidget(
          wrap(
            AsyncStateView<String>(
              value: retrying,
              loading: const Text('Home Skeleton'),
              onRetry: () async => retryCalls++,
              builder: (data) => Text(data),
            ),
          ),
        );

        expect(find.text('Home Skeleton'), findsOneWidget);
        expect(find.byType(ErrorView), findsNothing);

        // Fails again -> ErrorView reappears cleanly
        await tester.pumpWidget(
          wrap(
            AsyncStateView<String>(
              value: previousError,
              loading: const Text('Home Skeleton'),
              onRetry: () async => retryCalls++,
              builder: (data) => Text(data),
            ),
          ),
        );

        expect(find.byType(ErrorView), findsOneWidget);

        // Succeeds -> renders screen data
        await tester.pumpWidget(
          wrap(
            AsyncStateView<String>(
              value: const AsyncData<String>('Loaded Feed'),
              loading: const Text('Home Skeleton'),
              onRetry: () async => retryCalls++,
              builder: (data) => Text(data),
            ),
          ),
        );

        expect(find.text('Loaded Feed'), findsOneWidget);
        expect(find.text('Home Skeleton'), findsNothing);
        expect(find.byType(ErrorView), findsNothing);
      },
    );

    testWidgets(
      'preserves loaded content during pull-to-refresh (copyWithPrevious with AsyncData)',
      (tester) async {
        const loaded = AsyncData<String>('Existing Feed');
        final refreshing =
            const AsyncLoading<String>().copyWithPrevious(loaded);

        await tester.pumpWidget(
          wrap(
            AsyncStateView<String>(
              value: refreshing,
              loading: const Text('Home Skeleton'),
              builder: (data) => Text(data),
            ),
          ),
        );

        expect(find.text('Existing Feed'), findsOneWidget);
        expect(find.text('Home Skeleton'), findsNothing);
      },
    );
  });
}
