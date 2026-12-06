import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/app/app.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/aadhaar_verification_screen.dart';
import 'package:tknowage/features/kyc/presentation/kyc_status_screen.dart';
import 'package:tknowage/features/kyc/presentation/verification_document_screen.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/presentation/profile_screen.dart';

void main() {
  setUp(() {
    RouteGuards.setAuthenticated();
  });

  tearDown(() {
    RouteGuards.reset();
  });

  testWidgets(
      'Profile -> KYC Status -> KYC Document -> Aadhaar -> back steps return to Profile, never Home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
          kycRepositoryProvider.overrideWithValue(MockKycRepository()),
        ],
        child: const T9AApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final BuildContext rootContext = tester.element(find.byType(MaterialApp));

    // 1. Navigate to Profile tab
    AppNavigator.toProfile(rootContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ProfileScreen), findsOneWidget);

    // 2. Open KYC Status from Profile
    final BuildContext profileContext =
        tester.element(find.byType(ProfileScreen));
    AppNavigator.toKycStatus(profileContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(KycStatusScreen), findsOneWidget);

    // 3. Open KYC Document selection
    final BuildContext kycStatusContext =
        tester.element(find.byType(KycStatusScreen));
    AppNavigator.toKycDocument(kycStatusContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(VerificationDocumentScreen), findsOneWidget);

    // 4. Open Aadhaar verification
    final BuildContext documentContext =
        tester.element(find.byType(VerificationDocumentScreen));
    AppNavigator.toKycAadhaar(documentContext);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AadhaarVerificationScreen), findsOneWidget);

    // 5. Tap back arrow on Aadhaar verification screen
    final aadhaarBackBtn = find.byTooltip('Back');
    if (aadhaarBackBtn.evaluate().isNotEmpty) {
      await tester.tap(aadhaarBackBtn);
    } else {
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Must be back on VerificationDocumentScreen (NOT Home!)
    expect(find.byType(VerificationDocumentScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // 6. Tap back arrow on Verification Document screen
    final docBackBtn = find.byTooltip('Back');
    if (docBackBtn.evaluate().isNotEmpty) {
      await tester.tap(docBackBtn);
    } else {
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Must be back on KycStatusScreen (NOT Home!)
    expect(find.byType(KycStatusScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // 7. Tap close button on KYC Status screen
    final closeBtn = find.byTooltip('Close');
    if (closeBtn.evaluate().isNotEmpty) {
      await tester.tap(closeBtn);
    } else {
      await tester.tap(find.byIcon(Icons.close_rounded));
    }
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // Must be back on ProfileScreen (NOT Home!)
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });
}
