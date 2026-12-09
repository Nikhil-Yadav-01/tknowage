import 'package:flutter/material.dart';

import '../../domain/models/scan_mode.dart';

/// Top bar, mode subtitle, torch button, and manual-entry trigger rendered over
/// the live camera viewfinder inside [BookScannerScreen].
class ScannerChromeOverlay extends StatelessWidget {
  final BookScanMode mode;
  final String? bookTitleHint;
  final Rect scanWindow;
  final bool isTorchOn;
  final Color accentColor;
  final VoidCallback onBack;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleTorch;
  final VoidCallback onManualEntry;

  const ScannerChromeOverlay({
    super.key,
    required this.mode,
    this.bookTitleHint,
    required this.scanWindow,
    required this.isTorchOn,
    required this.accentColor,
    required this.onBack,
    required this.onSwitchCamera,
    required this.onToggleTorch,
    required this.onManualEntry,
  });

  String get _titleText {
    switch (mode) {
      case BookScanMode.receive:
        return 'Receive Your Book';
      case BookScanMode.returnBook:
        return 'Return Your Book';
      case BookScanMode.auto:
        return 'Scan Book QR Code';
    }
  }

  String get _subtitleText {
    final hint = bookTitleHint?.trim() ?? '';
    if (hint.isNotEmpty) return 'Scanning copy for $hint';
    if (mode.isReturn) return 'Scan the QR/barcode on the returning book';
    if (mode.isReceive) return 'Scan the barcode/QR code on the book';
    return 'Scan printed book QR/barcode to receive or return';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: onBack,
                  ),
                  const Spacer(),
                  _BrandPill(accentColor: accentColor),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.cameraswitch_outlined,
                      color: Colors.white,
                    ),
                    onPressed: onSwitchCamera,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: topPadding + 56,
          left: 20,
          right: 20,
          child: Column(
            children: [
              Text(
                _titleText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _subtitleText,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
              ),
            ],
          ),
        ),
        Positioned(
          top: scanWindow.bottom + 20,
          left: 0,
          right: 0,
          child: Center(
            child: InkWell(
              onTap: onToggleTorch,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isTorchOn
                      ? accentColor
                      : Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isTorchOn
                        ? accentColor
                        : Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  isTorchOn ? Icons.flash_on : Icons.flash_off,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 28,
          left: 24,
          right: 24,
          child: SafeArea(
            child: Column(
              children: [
                const Text(
                  'Align the barcode/QR code within the frame',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit_note, size: 20),
                  label: const Text(
                    'Enter Code Manually',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  onPressed: onManualEntry,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandPill extends StatelessWidget {
  final Color accentColor;

  const _BrandPill({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'TKNOWAGE',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
