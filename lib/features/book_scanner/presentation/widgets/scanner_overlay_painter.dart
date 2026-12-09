import 'package:flutter/material.dart';

/// Custom painter that draws the dimmed cutout mask, corner brackets,
/// and animated horizontal laser scan beam inside [scanWindow].
class ScannerOverlayPainter extends CustomPainter {
  final Rect scanWindow;
  final double borderRadius;
  final double laserPosition;
  final Color accentColor;
  final Color laserColor;

  ScannerOverlayPainter({
    required this.scanWindow,
    this.borderRadius = 16.0,
    required this.laserPosition,
    this.accentColor = const Color(0xFF00B4D8),
    this.laserColor = const Color(0xFF06D6A0),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final cornerPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cutoutRRect = RRect.fromRectAndRadius(
      scanWindow,
      Radius.circular(borderRadius),
    );
    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      Path()..addRRect(cutoutRRect),
    );

    canvas.drawPath(overlayPath, backgroundPaint);
    canvas.drawRRect(cutoutRRect, borderPaint);

    _drawCorners(canvas, cornerPaint);
    _drawLaser(canvas);
  }

  void _drawCorners(Canvas canvas, Paint cornerPaint) {
    const cornerLength = 32.0;
    final left = scanWindow.left;
    final top = scanWindow.top;
    final right = scanWindow.right;
    final bottom = scanWindow.bottom;
    final r = borderRadius;

    canvas.drawPath(
      Path()
        ..moveTo(left, top + cornerLength)
        ..lineTo(left, top + r)
        ..quadraticBezierTo(left, top, left + r, top)
        ..lineTo(left + cornerLength, top),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - cornerLength, top)
        ..lineTo(right - r, top)
        ..quadraticBezierTo(right, top, right, top + r)
        ..lineTo(right, top + cornerLength),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - cornerLength)
        ..lineTo(left, bottom - r)
        ..quadraticBezierTo(left, bottom, left + r, bottom)
        ..lineTo(left + cornerLength, bottom),
      cornerPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - cornerLength, bottom)
        ..lineTo(right - r, bottom)
        ..quadraticBezierTo(right, bottom, right, bottom - r)
        ..lineTo(right, bottom - cornerLength),
      cornerPaint,
    );
  }

  void _drawLaser(Canvas canvas) {
    final laserY = scanWindow.top + scanWindow.height * laserPosition;
    final rect = Rect.fromLTWH(
      scanWindow.left,
      laserY - 2,
      scanWindow.width,
      4,
    );
    final laserPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          laserColor.withValues(alpha: 0.8),
          Colors.white,
          laserColor.withValues(alpha: 0.8),
          Colors.transparent,
        ],
        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      ).createShader(rect)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(scanWindow.left + 10, laserY),
      Offset(scanWindow.right - 10, laserY),
      laserPaint,
    );

    final glowPaint = Paint()
      ..color = laserColor.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(
      Rect.fromLTWH(scanWindow.left + 10, laserY - 8, scanWindow.width - 20, 16),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) {
    return oldDelegate.laserPosition != laserPosition ||
        oldDelegate.scanWindow != scanWindow ||
        oldDelegate.accentColor != accentColor;
  }
}
