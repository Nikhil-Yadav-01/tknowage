import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_links.dart';

typedef ExternalUrlHandler = Future<bool> Function(Uri uri, LaunchMode mode);

/// Testable cross-platform launcher for official web pages, helpline calls,
/// and support emails.
abstract class ExternalLinkService {
  Future<bool> openUrl(String url);
  Future<bool> callHelpline();
  Future<bool> emailSupport({String? subject});
}

/// Live implementation backed by `package:url_launcher`.
class UrlLauncherExternalLinkService implements ExternalLinkService {
  final ExternalUrlHandler? launchOverride;

  const UrlLauncherExternalLinkService({this.launchOverride});

  static Uri buildPhoneUri([String dialNumber = AppLinks.helplineDial]) =>
      Uri(scheme: 'tel', path: dialNumber.trim());

  static Uri buildEmailUri({
    String email = AppLinks.supportEmail,
    String? subject,
  }) =>
      Uri(
        scheme: 'mailto',
        path: email.trim(),
        queryParameters:
            subject != null && subject.trim().isNotEmpty
                ? {'subject': subject.trim()}
                : null,
      );

  static Uri? tryParseWebUri(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  Future<bool> _launch(Uri uri) async {
    final mode = kIsWeb
        ? LaunchMode.platformDefault
        : (uri.scheme == 'http' || uri.scheme == 'https'
            ? LaunchMode.externalApplication
            : LaunchMode.platformDefault);
    try {
      return launchOverride != null
          ? await launchOverride!(uri, mode)
          : await launchUrl(uri, mode: mode);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openUrl(String url) async {
    final uri = tryParseWebUri(url);
    if (uri == null) return false;
    return _launch(uri);
  }

  @override
  Future<bool> callHelpline() => _launch(buildPhoneUri());

  @override
  Future<bool> emailSupport({String? subject}) =>
      _launch(buildEmailUri(subject: subject ?? 'TKNOWAGE Support Request'));
}

/// Global provider for launching external web, phone, and email links.
final externalLinkServiceProvider = Provider<ExternalLinkService>(
  (ref) => const UrlLauncherExternalLinkService(),
);
