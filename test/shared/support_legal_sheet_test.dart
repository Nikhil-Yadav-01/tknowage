import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/external_link_service.dart';
import 'package:tknowage/shared/presentation/components/support_legal_sheet.dart';

class _RecordingExternalLinkService implements ExternalLinkService {
  _RecordingExternalLinkService({this.shouldSucceed = true});

  final bool shouldSucceed;
  int helplineCalls = 0;
  final List<String?> emailSubjects = <String?>[];
  final List<String> openedUrls = <String>[];

  @override
  Future<bool> callHelpline() async {
    helplineCalls++;
    return shouldSucceed;
  }

  @override
  Future<bool> emailSupport({String? subject}) async {
    emailSubjects.add(subject);
    return shouldSucceed;
  }

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return shouldSucceed;
  }
}

Widget _buildSheetHost(_RecordingExternalLinkService service) {
  return ProviderScope(
    overrides: [
      externalLinkServiceProvider.overrideWithValue(service),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) => Center(
            child: ElevatedButton(
              onPressed: () => showSupportLegalSheet(context, ref),
              child: const Text('Open Support'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('SupportLegalSheet', () {
    testWidgets('renders all support & legal entries and invokes link service',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spy = _RecordingExternalLinkService();
      await tester.pumpWidget(_buildSheetHost(spy));

      await tester.tap(find.text('Open Support'));
      await tester.pumpAndSettle();

      expect(find.byType(SupportLegalSheet), findsOneWidget);
      expect(find.text(AppLinks.helplineDisplay), findsOneWidget);
      expect(find.text(AppLinks.supportEmail), findsOneWidget);
      expect(find.text('Contact Us'), findsOneWidget);
      expect(find.text('About TKNOWAGE'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);

      await tester.tap(find.text(AppLinks.helplineDisplay));
      await tester.pump();
      expect(spy.helplineCalls, 1);

      await tester.tap(find.text(AppLinks.supportEmail));
      await tester.pump();
      expect(spy.emailSubjects.length, 1);

      await tester.tap(find.text('Contact Us'));
      await tester.pump();

      await tester.tap(find.text('About TKNOWAGE'));
      await tester.pump();

      await tester.tap(find.text('Privacy Policy'));
      await tester.pump();

      await tester.tap(find.text('Terms of Service'));
      await tester.pump();

      expect(
        spy.openedUrls,
        [
          AppLinks.contactUrl,
          AppLinks.aboutUsUrl,
          AppLinks.privacyPolicyUrl,
          AppLinks.termsUrl,
        ],
      );
    });

    testWidgets('copies target to clipboard and notifies user when launch fails',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final failingSpy = _RecordingExternalLinkService(shouldSucceed: false);
      await tester.pumpWidget(_buildSheetHost(failingSpy));

      await tester.tap(find.text('Open Support'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLinks.supportEmail));
      await tester.pumpAndSettle();

      expect(copiedText, AppLinks.supportEmail);
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
