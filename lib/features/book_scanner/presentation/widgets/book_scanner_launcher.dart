import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/permissions/camera_permission_service.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_dialog.dart';
import '../../domain/models/scan_mode.dart';
import '../../domain/models/scanned_book_order.dart';
import '../providers/book_scanner_controller.dart';
import 'manual_code_dialog.dart';

/// Pre-checks & requests camera permission before opening [BookScannerScreen],
/// and handles clean denial dialogs + manual code verification fallback.
class BookScannerLauncher {
  BookScannerLauncher._();

  /// Checks/requests camera permission, opens the scanner when granted, or
  /// prompts with retry/settings/manual entry when denied without pushing a
  /// broken camera route.
  static Future<ScannedBookOrder?> open(
    BuildContext context,
    WidgetRef ref, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) async {
    final permissionService = ref.read(cameraPermissionServiceProvider);
    var status = await permissionService.checkStatus();

    if (status == CameraPermissionStatus.denied) {
      status = await permissionService.requestPermission();
    }

    if (!context.mounted) return null;

    if (status == CameraPermissionStatus.granted) {
      return AppNavigator.toBookScanner(
        context,
        mode: mode,
        expectedOrderId: expectedOrderId,
        bookTitleHint: bookTitleHint,
      );
    }

    return _handlePermissionBlocked(
      context,
      ref,
      status: status,
      mode: mode,
      expectedOrderId: expectedOrderId,
      bookTitleHint: bookTitleHint,
    );
  }

  /// Shared verification + navigation helper for scanned or manually typed codes.
  static Future<ScannedBookOrder?> verifyAndOpenOrder(
    BuildContext context,
    WidgetRef ref, {
    required String rawCode,
    required BookScanMode mode,
    String? expectedOrderId,
  }) async {
    final trimmed = rawCode.trim();
    if (trimmed.isEmpty) return null;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final order = await ref
          .read(bookScannerControllerProvider.notifier)
          .verifyCode(
            trimmed,
            expectedOrderId: expectedOrderId,
            mode: mode,
          );

      if (!context.mounted) return null;
      Navigator.of(context, rootNavigator: true).pop();

      return AppNavigator.toVerifyBookOrder(
        context,
        order: order,
        mode: mode,
      );
    } catch (error) {
      if (!context.mounted) return null;
      Navigator.of(context, rootNavigator: true).pop();
      context.showErrorSnackBar(
        error.toString().replaceFirst('Exception: ', ''),
      );
      return null;
    }
  }

  static Future<ScannedBookOrder?> _handlePermissionBlocked(
    BuildContext context,
    WidgetRef ref, {
    required CameraPermissionStatus status,
    required BookScanMode mode,
    String? expectedOrderId,
    String? bookTitleHint,
  }) async {
    final isForeverDenied =
        status == CameraPermissionStatus.permanentlyDenied ||
        status == CameraPermissionStatus.restricted;
    final permissionService = ref.read(cameraPermissionServiceProvider);

    final choice = await showDialog<_PermissionPromptAction>(
      context: context,
      builder: (dialogContext) => AppDialog(
        icon: Icons.videocam_off_rounded,
        tone: AppDialogTone.warning,
        title: 'Camera Permission Needed',
        message: isForeverDenied
            ? 'Camera access is disabled in app settings. Enable Camera permission to scan book QR codes, or enter the code manually.'
            : 'Camera access is required to scan the QR or barcode on the book. You can allow access or enter the printed code manually.',
        showCloseButton: true,
        actions: [
          AppDialogAction(
            label: 'Enter Manually',
            onPressed: () =>
                Navigator.of(dialogContext).pop(_PermissionPromptAction.manual),
          ),
          AppDialogAction(
            label: isForeverDenied ? 'Open Settings' : 'Allow Camera',
            isPrimary: true,
            onPressed: () => Navigator.of(dialogContext).pop(
              isForeverDenied
                  ? _PermissionPromptAction.openSettings
                  : _PermissionPromptAction.retry,
            ),
          ),
        ],
      ),
    );

    if (!context.mounted || choice == null) return null;

    switch (choice) {
      case _PermissionPromptAction.retry:
        final next = await permissionService.requestPermission();
        if (!context.mounted) return null;
        if (next == CameraPermissionStatus.granted) {
          return AppNavigator.toBookScanner(
            context,
            mode: mode,
            expectedOrderId: expectedOrderId,
            bookTitleHint: bookTitleHint,
          );
        }
        return _handlePermissionBlocked(
          context,
          ref,
          status: next,
          mode: mode,
          expectedOrderId: expectedOrderId,
          bookTitleHint: bookTitleHint,
        );
      case _PermissionPromptAction.openSettings:
        await permissionService.openAppSettings();
        return null;
      case _PermissionPromptAction.manual:
        return _openManualCodeFlow(
          context,
          ref,
          mode: mode,
          expectedOrderId: expectedOrderId,
        );
    }
  }

  static Future<ScannedBookOrder?> _openManualCodeFlow(
    BuildContext context,
    WidgetRef ref, {
    required BookScanMode mode,
    String? expectedOrderId,
  }) async {
    String? submittedCode;
    await ManualCodeDialog.show(
      context,
      onSubmit: (code) => submittedCode = code,
    );
    if (!context.mounted || submittedCode == null) return null;
    return verifyAndOpenOrder(
      context,
      ref,
      rawCode: submittedCode!,
      mode: mode,
      expectedOrderId: expectedOrderId,
    );
  }
}

enum _PermissionPromptAction { retry, openSettings, manual }
