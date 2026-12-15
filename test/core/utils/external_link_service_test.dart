import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/constants/app_links.dart';
import 'package:tknowage/core/utils/external_link_service.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('UrlLauncherExternalLinkService', () {
    test('buildPhoneUri builds tel URI using default helpline dial number', () {
      final uri = UrlLauncherExternalLinkService.buildPhoneUri();
      expect(uri.scheme, 'tel');
      expect(uri.path, AppLinks.helplineDial);
    });

    test('buildEmailUri builds mailto URI with optional subject', () {
      final uri = UrlLauncherExternalLinkService.buildEmailUri(
        subject: 'TKNOWAGE Support',
      );
      expect(uri.scheme, 'mailto');
      expect(uri.path, AppLinks.supportEmail);
      expect(uri.queryParameters['subject'], 'TKNOWAGE Support');
    });

    test('tryParseWebUri accepts http/https and rejects invalid schemes', () {
      expect(
        UrlLauncherExternalLinkService.tryParseWebUri(AppLinks.privacyPolicyUrl),
        Uri.parse(AppLinks.privacyPolicyUrl),
      );
      expect(
        UrlLauncherExternalLinkService.tryParseWebUri('http://example.com'),
        Uri.parse('http://example.com'),
      );
      expect(
        UrlLauncherExternalLinkService.tryParseWebUri('javascript:alert(1)'),
        isNull,
      );
      expect(
        UrlLauncherExternalLinkService.tryParseWebUri('not a valid uri'),
        isNull,
      );
    });

    test('openUrl launches valid web URI with externalApplication mode',
        () async {
      Uri? launchedUri;
      LaunchMode? launchedMode;
      final service = UrlLauncherExternalLinkService(
        launchOverride: (uri, mode) async {
          launchedUri = uri;
          launchedMode = mode;
          return true;
        },
      );

      final result = await service.openUrl(AppLinks.termsUrl);

      expect(result, isTrue);
      expect(launchedUri, Uri.parse(AppLinks.termsUrl));
      expect(launchedMode, LaunchMode.externalApplication);
    });

    test('openUrl returns false without launching on invalid URL', () async {
      var called = false;
      final service = UrlLauncherExternalLinkService(
        launchOverride: (uri, mode) async {
          called = true;
          return true;
        },
      );

      final result = await service.openUrl('ftp://tknowage.in/file');

      expect(result, isFalse);
      expect(called, isFalse);
    });

    test('callHelpline and emailSupport return false when launcher throws',
        () async {
      final service = UrlLauncherExternalLinkService(
        launchOverride: (uri, mode) async {
          throw Exception('Platform failure');
        },
      );

      expect(await service.callHelpline(), isFalse);
      expect(await service.emailSupport(subject: 'Help'), isFalse);
    });

    test('AppLinks.bookInfoUrl builds web deep-link URL with listing ID', () {
      expect(
        AppLinks.bookInfoUrl(1111),
        'https://tknowage.in/bookinfo/1111',
      );
    });
  });
}
