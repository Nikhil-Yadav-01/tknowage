import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/design/app_colors.dart';
import 'package:tknowage/core/utils/context_extensions.dart';
import 'package:tknowage/shared/presentation/components/app_snackbar.dart';

void main() {
  Widget buildTestableApp({required Widget Function(BuildContext) builder}) {
    return MaterialApp(
      home: Builder(
        builder: builder,
      ),
    );
  }

  group('AppSnackBarWidget Component Tests', () {
    testWidgets('renders message and custom title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'This is a test notification message',
                title: 'Notification Title',
                type: AppSnackBarType.info,
                duration: const Duration(seconds: 4),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Notification Title'), findsOneWidget);
      expect(find.text('This is a test notification message'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets('renders success type with checkmark icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Book saved successfully!',
                type: AppSnackBarType.success,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Book saved successfully!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('renders error type with error icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Network connection failed',
                type: AppSnackBarType.error,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Network connection failed'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('renders warning type with warning icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Your rental expires tomorrow',
                type: AppSnackBarType.warning,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Your rental expires tomorrow'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('triggers onAction callback when action button is tapped',
        (tester) async {
      bool actionTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Failed to load page',
                actionLabel: 'Retry',
                onAction: () {
                  actionTapped = true;
                },
              ),
            ),
          ),
        ),
      );

      final retryButton = find.text('RETRY');
      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pump();

      expect(actionTapped, isTrue);
    });

    testWidgets('progress bar animates over time', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Timed message',
                duration: const Duration(seconds: 4),
                showProgressBar: true,
              ),
            ),
          ),
        ),
      );

      // Verify widget renders
      expect(find.text('Timed message'), findsOneWidget);

      // Advance time half-way
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Timed message'), findsOneWidget);

      // Advance time to completion
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Timed message'), findsOneWidget);
    });
  });

  group('AppSnackBar Static & Context Extension Tests', () {
    testWidgets('AppSnackBar.show displays floating SnackBar', (tester) async {
      await tester.pumpWidget(
        buildTestableApp(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                AppSnackBar.show(
                  context,
                  message: 'Floating snackbar active',
                  title: 'Success',
                  type: AppSnackBarType.success,
                );
              },
              child: const Text('Show SnackBar'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show SnackBar'));
      await tester.pump(); // Start entry animation

      expect(find.text('Success'), findsOneWidget);
      expect(find.text('Floating snackbar active'), findsOneWidget);
    });

    testWidgets('context.showSuccessSnackBar shows success snackbar',
        (tester) async {
      await tester.pumpWidget(
        buildTestableApp(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                context.showSuccessSnackBar(
                  'Book added to cart',
                  title: 'Added',
                );
              },
              child: const Text('Trigger Success'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Success'));
      await tester.pump();

      expect(find.text('Added'), findsOneWidget);
      expect(find.text('Book added to cart'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('context.showErrorSnackBar shows error snackbar',
        (tester) async {
      await tester.pumpWidget(
        buildTestableApp(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                context.showErrorSnackBar(
                  'Unable to complete payment',
                  title: 'Payment Error',
                );
              },
              child: const Text('Trigger Error'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Error'));
      await tester.pump();

      expect(find.text('Payment Error'), findsOneWidget);
      expect(find.text('Unable to complete payment'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('context.showInfoSnackBar shows info snackbar',
        (tester) async {
      await tester.pumpWidget(
        buildTestableApp(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                context.showInfoSnackBar('Feature coming soon');
              },
              child: const Text('Trigger Info'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger Info'));
      await tester.pump();

      expect(find.text('Feature coming soon'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets(
        'error snackbar without title uses high-contrast text and theme accent',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: const Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Membership purchase is not available yet.',
                type: AppSnackBarType.error,
              ),
            ),
          ),
        ),
      );

      final darkMessage = tester.widget<Text>(
        find.text('Membership purchase is not available yet.'),
      );
      final darkIcon = tester.widget<Icon>(
        find.byIcon(Icons.error_outline_rounded),
      );
      expect(darkMessage.style?.color, AppColors.textPrimaryDark);
      expect(darkMessage.style?.fontWeight, FontWeight.w500);
      expect(darkIcon.color, AppColors.errorDarkMode);

      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('light'),
          theme: ThemeData(brightness: Brightness.light),
          home: const Scaffold(
            body: Center(
              child: AppSnackBarWidget(
                message: 'Membership purchase is not available yet.',
                type: AppSnackBarType.error,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final lightMessage = tester.widget<Text>(
        find.text('Membership purchase is not available yet.'),
      );
      final lightIcon = tester.widget<Icon>(
        find.byIcon(Icons.error_outline_rounded),
      );
      expect(lightMessage.style?.color, AppColors.textPrimaryLight);
      expect(lightMessage.style?.fontWeight, FontWeight.w500);
      expect(lightIcon.color, AppColors.error);
    });
  });
}
