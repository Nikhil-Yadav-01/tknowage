import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tknowage/core/utils/share_service.dart';

void main() {
  group('SharePlusService Tests', () {
    test('returns unavailable for empty text', () async {
      const service = SharePlusService();
      expect(await service.shareText(text: '   '), ShareOutcome.unavailable);
    });

    test('returns shared/dismissed when native share sheet resolves', () async {
      final successService = SharePlusService(
        shareOverride: (text, subject) async {
          expect(text, contains('Atomic Habits'));
          expect(subject, 'Atomic Habits on T9A');
          return const ShareResult('com.whatsapp', ShareResultStatus.success);
        },
      );
      expect(
        await successService.shareText(
          text: 'Check out Atomic Habits',
          subject: 'Atomic Habits on T9A',
        ),
        ShareOutcome.shared,
      );

      final dismissedService = SharePlusService(
        shareOverride: (_, _) async => ShareResult.unavailable,
        clipboardOverride: (_) async {},
      );
      expect(
        await dismissedService.shareText(text: 'Hello'),
        ShareOutcome.copiedToClipboard,
      );
    });

    test('falls back to clipboard copy when native sharing throws', () async {
      String? copiedText;
      final fallbackService = SharePlusService(
        shareOverride: (_, _) async => throw UnimplementedError('Not supported'),
        clipboardOverride: (text) async {
          copiedText = text;
        },
      );

      final outcome = await fallbackService.shareText(text: 'https://tknowage.in');
      expect(outcome, ShareOutcome.copiedToClipboard);
      expect(copiedText, 'https://tknowage.in');
    });
  });
}
