import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Fallback panel displayed when the platform camera is unavailable
/// (e.g. emulator, desktop, or denied camera permission).
class ScannerCameraFallback extends StatelessWidget {
  final VoidCallback onManualEntry;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onBack;
  final bool isPermissionDenied;
  final Color accentColor;

  const ScannerCameraFallback({
    super.key,
    required this.onManualEntry,
    required this.accentColor,
    this.onOpenSettings,
    this.onBack,
    this.isPermissionDenied = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foregroundOnAccent =
        ThemeData.estimateBrightnessForColor(accentColor) == Brightness.dark
            ? Colors.white
            : const Color(0xFF061523);

    return ColoredBox(
      color: colors.surface,
      child: SafeArea(
        child: Column(
          children: [
            if (onBack != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: colors.onSurface),
                    onPressed: onBack,
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.videocam_off_outlined,
                            color: accentColor,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          isPermissionDenied
                              ? 'Camera Permission Required'
                              : 'Camera Not Available',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isPermissionDenied
                              ? 'Allow camera access in app settings to scan book QR codes, or enter the printed code manually.'
                              : 'Camera preview is unavailable on ${defaultTargetPlatform.name}. Enter the QR or barcode value manually below.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (isPermissionDenied && onOpenSettings != null) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: foregroundOnAccent,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.settings_outlined),
                              label: const Text('Open App Settings'),
                              onPressed: onOpenSettings,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: isPermissionDenied
                              ? OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.keyboard),
                                  label: const Text('Enter Code Manually'),
                                  onPressed: onManualEntry,
                                )
                              : ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accentColor,
                                    foregroundColor: foregroundOnAccent,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.keyboard),
                                  label: const Text('Enter Code Manually'),
                                  onPressed: onManualEntry,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
