import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Fallback panel displayed when the platform camera is unavailable
/// (e.g. emulator, desktop, or denied camera permission).
class ScannerCameraFallback extends StatelessWidget {
  final VoidCallback onManualEntry;
  final Color accentColor;

  const ScannerCameraFallback({
    super.key,
    required this.onManualEntry,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF08101C),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16253B),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1E3555)),
              ),
              child: const Icon(
                Icons.videocam_off_outlined,
                color: Color(0xFF94A3B8),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Camera Not Available',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Camera preview is unavailable on ${defaultTargetPlatform.name}. '
              'Enter the QR or barcode value manually below.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.keyboard),
              label: const Text('Enter Code Manually'),
              onPressed: onManualEntry,
            ),
          ],
        ),
      ),
    );
  }
}
