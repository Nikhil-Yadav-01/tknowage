import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/profile/presentation/widgets/profile_dialogs.dart';
import 'package:tknowage/shared/presentation/components/app_dialog.dart';
import 'package:tknowage/shared/presentation/components/verification_required_dialog.dart';

void main() {
  group('AppDialog Widget Tests', () {
    testWidgets('renders title, message, highlightContent, and 2 split actions',
        (tester) async {
      var cancelled = false;
      var confirmed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: AppDialog(
              icon: Icons.verified_user_outlined,
              tone: AppDialogTone.info,
              title: 'KYC Verification Required',
              message: 'Complete verification before proceeding.',
              highlightContent: const Text('Step 1: Aadhaar Verification'),
              showCloseButton: true,
              actions: [
                AppDialogAction(
                  label: 'Not Now',
                  onPressed: () => cancelled = true,
                ),
                AppDialogAction(
                  label: 'Complete KYC',
                  isPrimary: true,
                  onPressed: () => confirmed = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.text('KYC Verification Required'), findsOneWidget);
      expect(find.text('Complete verification before proceeding.'), findsOneWidget);
      expect(find.text('Step 1: Aadhaar Verification'), findsOneWidget);

      await tester.tap(find.text('Not Now'));
      await tester.tap(find.text('Complete KYC'));
      expect(cancelled, isTrue);
      expect(confirmed, isTrue);
    });

    testWidgets('renders 3 stacked actions cleanly in dark theme',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: AppDialog(
              icon: Icons.location_searching_rounded,
              tone: AppDialogTone.warning,
              title: 'Turn On Location',
              message: 'Enable GPS to detect your coordinates.',
              actions: [
                AppDialogAction(
                  label: 'Turn On Location',
                  isPrimary: true,
                  onPressed: () {},
                ),
                AppDialogAction(
                  label: 'Submit Without GPS',
                  onPressed: () {},
                ),
                AppDialogAction(
                  label: 'Cancel',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Turn On Location'), findsNWidgets(2));
      expect(find.text('Submit Without GPS'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('showLogoutConfirmDialog triggers onConfirm only on Logout tap',
        (tester) async {
      var loggedOut = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showLogoutConfirmDialog(
                  context,
                  onConfirm: () => loggedOut = true,
                ),
                child: const Text('Open Logout'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Logout'));
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsOneWidget);
      expect(find.text('Logout'), findsNWidgets(2));

      await tester.tap(find.text('Logout').last);
      await tester.pumpAndSettle();
      expect(loggedOut, isTrue);
      expect(find.byType(AppDialog), findsNothing);
    });

    testWidgets('showVerificationRequiredDialog renders KYC gate with AppDialog',
        (tester) async {
      const pendingUser = AuthUser(
        id: 'u1',
        name: 'Test Reader',
        email: 'reader@example.com',
        phoneNumber: '9876543210',
        isPhoneVerified: true,
        isKycVerified: false,
        verificationProgress: VerificationProgress(
          isPhoneVerified: true,
          isBankDetailsAdded: true,
          serverKycStatus: ServerKycStatus.pending,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showVerificationRequiredDialog(
                  context,
                  user: pendingUser,
                  actionLabel: 'complete checkout',
                ),
                child: const Text('Check Gate'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Check Gate'));
      await tester.pumpAndSettle();

      expect(find.byType(AppDialog), findsOneWidget);
      expect(find.text('KYC Approval Pending'), findsOneWidget);
      expect(find.text('View KYC Status'), findsOneWidget);

      await tester.tap(find.text('Not Now'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsNothing);
    });
  });
}
