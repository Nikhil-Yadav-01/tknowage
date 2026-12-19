import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../errors/app_failure.dart';
import '../network/api_client.dart';
import '../utils/context_extensions.dart';

/// Result metadata returned after saving an invoice file.
class SavedInvoiceFile {
  final String uri;
  final String displayName;
  final String savedPath;
  final String mimeType;
  final bool savedToDownloads;

  const SavedInvoiceFile({
    required this.uri,
    required this.displayName,
    required this.savedPath,
    required this.mimeType,
    required this.savedToDownloads,
  });
}

/// Centralized helper for saving authenticated invoice downloads directly into
/// the device Downloads folder (Android MediaStore) and opening them.
class InvoiceDownloader {
  InvoiceDownloader._();

  static const MethodChannel channel =
      MethodChannel('com.rudraksha.tknowage/invoice_downloads');

  /// Test hook allowing widget/unit tests to override Android platform check.
  @visibleForTesting
  static bool? debugIsAndroidOverride;

  static bool get _isAndroid =>
      debugIsAndroidOverride ??
      (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  /// Sanitizes a suggested filename and infers an extension from [contentType]
  /// when the server does not supply one.
  static String resolveFileName({
    String? serverFileName,
    required String fallbackBaseName,
    required String contentType,
  }) {
    final candidate = (serverFileName?.trim().isNotEmpty ?? false)
        ? serverFileName!.trim()
        : fallbackBaseName.trim();
    var clean = candidate
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (clean.isEmpty) clean = 'invoice';

    final hasKnownExt =
        RegExp(r'\.(pdf|html|htm|png|jpg|jpeg|txt)$', caseSensitive: false)
            .hasMatch(clean);
    if (!hasKnownExt) {
      clean = '$clean.${_extensionForMime(contentType)}';
    }
    return clean;
  }

  static String _extensionForMime(String mimeType) {
    final lower = mimeType.toLowerCase();
    if (lower.contains('html')) return 'html';
    if (lower.contains('png')) return 'png';
    if (lower.contains('jpeg') || lower.contains('jpg')) return 'jpg';
    if (lower.contains('plain')) return 'txt';
    return 'pdf';
  }

  /// Saves [file] directly to Downloads on Android (or shares on other platforms).
  static Future<SavedInvoiceFile> saveFile(
    DownloadedFile file, {
    required String fallbackFileName,
  }) async {
    final mime = file.contentType.trim().isNotEmpty
        ? file.contentType.trim()
        : 'application/pdf';
    final fileName = resolveFileName(
      serverFileName: file.fileName,
      fallbackBaseName: fallbackFileName,
      contentType: mime,
    );

    if (_isAndroid) {
      final result = await channel.invokeMapMethod<String, dynamic>(
        'saveToDownloads',
        {
          'bytes': file.bytes,
          'fileName': fileName,
          'mimeType': mime,
        },
      );
      if (result == null) {
        throw const ServerFailure('Could not save invoice to Downloads.');
      }
      return SavedInvoiceFile(
        uri: (result['uri'] ?? '').toString(),
        displayName: (result['displayName'] ?? fileName).toString(),
        savedPath: (result['savedPath'] ?? 'Downloads/$fileName').toString(),
        mimeType: mime,
        savedToDownloads: true,
      );
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(file.bytes, mimeType: mime, name: fileName)],
        title: fileName,
      ),
    );
    return SavedInvoiceFile(
      uri: '',
      displayName: fileName,
      savedPath: fileName,
      mimeType: mime,
      savedToDownloads: false,
    );
  }

  /// Opens a previously downloaded file URI (or the Downloads folder fallback).
  static Future<bool> openFile(SavedInvoiceFile saved) async {
    if (!_isAndroid || saved.uri.trim().isEmpty) return false;
    final opened = await channel.invokeMethod<bool>(
      'openFile',
      {
        'uri': saved.uri,
        'mimeType': saved.mimeType,
      },
    );
    return opened ?? false;
  }

  /// Runs the end-to-end UX flow:
  /// 1. Shows `"Downloading invoice..."` snackbar immediately.
  /// 2. Fetches bytes via [fetcher] and saves to Downloads.
  /// 3. Shows `"Invoice saved to Downloads"` with an **`Open`** action button.
  static Future<bool> runInvoiceDownload(
    BuildContext context, {
    required String fallbackFileName,
    required Future<DownloadedFile> Function() fetcher,
  }) async {
    context.showInfoSnackBar('Downloading invoice...');
    try {
      final file = await fetcher();
      final saved = await saveFile(file, fallbackFileName: fallbackFileName);
      if (!context.mounted) return true;

      if (saved.savedToDownloads) {
        context.showSuccessSnackBar(
          'Invoice saved to Downloads',
          duration: const Duration(seconds: 6),
          actionLabel: 'Open',
          onAction: () {
            openFile(saved);
          },
        );
      } else {
        context.showSuccessSnackBar('Invoice ready: ${saved.displayName}');
      }
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      context.showErrorSnackBar(AppFailure.from(e).message);
      return false;
    }
  }
}
