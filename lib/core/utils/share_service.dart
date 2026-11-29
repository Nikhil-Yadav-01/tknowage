import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Outcome of invoking the platform share sheet or clipboard fallback.
enum ShareOutcome {
  shared,
  dismissed,
  copiedToClipboard,
  unavailable,
}

typedef NativeShareHandler = Future<ShareResult> Function(
  String text,
  String? subject,
);

/// Abstract cross-platform share contract for testability.
abstract class ShareService {
  Future<ShareOutcome> shareText({
    required String text,
    String? subject,
  });
}

/// Production [ShareService] backed by `share_plus`, falling back cleanly to
/// system clipboard copy when native sharing is unavailable.
class SharePlusService implements ShareService {
  final NativeShareHandler? shareOverride;
  final Future<void> Function(String text)? clipboardOverride;

  const SharePlusService({
    this.shareOverride,
    this.clipboardOverride,
  });

  @override
  Future<ShareOutcome> shareText({
    required String text,
    String? subject,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return ShareOutcome.unavailable;

    try {
      final result = shareOverride != null
          ? await shareOverride!(trimmed, subject)
          : await SharePlus.instance.share(
              ShareParams(text: trimmed, subject: subject),
            );
      return switch (result.status) {
        ShareResultStatus.success => ShareOutcome.shared,
        ShareResultStatus.dismissed => ShareOutcome.dismissed,
        ShareResultStatus.unavailable => await _copyFallback(trimmed),
      };
    } catch (_) {
      return _copyFallback(trimmed);
    }
  }

  Future<ShareOutcome> _copyFallback(String text) async {
    try {
      if (clipboardOverride != null) {
        await clipboardOverride!(text);
      } else {
        await Clipboard.setData(ClipboardData(text: text));
      }
      return ShareOutcome.copiedToClipboard;
    } catch (_) {
      return ShareOutcome.unavailable;
    }
  }
}

/// Global Riverpod provider exposing [ShareService].
final shareServiceProvider = Provider<ShareService>((ref) {
  return const SharePlusService();
});
