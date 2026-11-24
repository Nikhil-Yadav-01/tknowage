import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Floating golden feather quill icon centered at the top of the luxury app bar.
class GoldenFeatherQuillIcon extends StatelessWidget {
  const GoldenFeatherQuillIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 22,
      child: CustomPaint(
        painter: _GoldenQuillPainter(),
      ),
    );
  }
}

class _GoldenQuillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-math.pi / 4.8);
    canvas.translate(-w * 0.5, -h * 0.5);

    // Quill feather body (left and right vanes)
    final featherPath = Path();
    featherPath.moveTo(w * 0.15, h * 0.85); // nib base
    featherPath.quadraticBezierTo(w * 0.35, h * 0.15, w * 0.85, h * 0.05); // top tip
    featherPath.quadraticBezierTo(w * 0.70, h * 0.55, w * 0.40, h * 0.88);
    featherPath.close();

    final featherGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFEF3C7), Color(0xFFFBBF24), Color(0xFFD97706), Color(0xFF92400E)],
      stops: [0.0, 0.35, 0.7, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final featherPaint = Paint()
      ..shader = featherGradient
      ..style = PaintingStyle.fill;

    // Soft radiant glow
    final glowPaint = Paint()
      ..color = const Color(0x66FFA000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(featherPath, glowPaint);
    canvas.drawPath(featherPath, featherPaint);

    // Center rachis/shaft
    final shaftPath = Path()
      ..moveTo(w * 0.10, h * 0.95)
      ..quadraticBezierTo(w * 0.45, h * 0.50, w * 0.85, h * 0.05);

    final shaftPaint = Paint()
      ..color = const Color(0xFFFFFBEB)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(shaftPath, shaftPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cascading green ivy / botanical leaves peeking in from the upper-left margin.
class BotanicalLeavesBranch extends StatelessWidget {
  const BotanicalLeavesBranch({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: 100,
        height: 120,
        child: CustomPaint(
          painter: _BotanicalLeavesPainter(),
        ),
      ),
    );
  }
}

class _BotanicalLeavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Elegant vine stem
    final stemPath = Path()
      ..moveTo(-5, 10)
      ..cubicTo(20, 25, 45, 45, 60, 85);

    final stemPaint = Paint()
      ..color = const Color(0xFF382419)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(stemPath, stemPaint);

    // Leaves along vine
    _drawLeaf(canvas, const Offset(16, 22), -0.7, 24, 14);
    _drawLeaf(canvas, const Offset(36, 38), 0.3, 28, 16);
    _drawLeaf(canvas, const Offset(32, 54), -0.9, 26, 15);
    _drawLeaf(canvas, const Offset(52, 68), 0.5, 30, 17);
    _drawLeaf(canvas, const Offset(62, 88), 0.0, 24, 14);
  }

  void _drawLeaf(Canvas canvas, Offset center, double angle, double length, double width) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(width * 0.6, -length * 0.4, 0, -length)
      ..quadraticBezierTo(-width * 0.6, -length * 0.4, 0, 0);

    // Drop shadow for natural depth
    final shadowPaint = Paint()
      ..color = const Color(0x28000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.save();
    canvas.translate(1, 2);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    // Leaf gradient: dark forest to fresh emerald
    final leafGradient = const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFF1B4D3E), Color(0xFF2E7D32), Color(0xFF4E9B79)],
    ).createShader(Rect.fromLTWH(-width, -length, width * 2, length));

    final leafPaint = Paint()
      ..shader = leafGradient
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, leafPaint);

    // Leaf vein
    final veinPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(width * 0.05, -length * 0.5, 0, -length * 0.9);

    final veinPaint = Paint()
      ..color = const Color(0x55A7F3D0)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    canvas.drawPath(veinPath, veinPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Vintage brass desk lamp shining down over a stack of antique books on the right margin.
class VintageDeskLampWithBooks extends StatelessWidget {
  const VintageDeskLampWithBooks({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: 115,
        height: 145,
        child: CustomPaint(
          painter: _DeskLampWithBooksPainter(),
        ),
      ),
    );
  }
}

class _DeskLampWithBooksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Radiant Amber Light Cone shining downwards
    final lightConePath = Path()
      ..moveTo(w * 0.52, h * 0.28) // lamp bulb origin
      ..lineTo(w * 0.05, h * 0.95)
      ..lineTo(w * 0.95, h * 0.95)
      ..close();

    final lightGradient = RadialGradient(
      center: const Alignment(0.04, -0.45),
      radius: 0.9,
      colors: [
        const Color(0x66FFD54F),
        const Color(0x33FFA000),
        const Color(0x10FFA000),
        Colors.transparent,
      ],
      stops: const [0.0, 0.35, 0.7, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final lightPaint = Paint()
      ..shader = lightGradient
      ..style = PaintingStyle.fill;

    canvas.drawPath(lightConePath, lightPaint);

    // 2. Brass Lamp Arched Stem & Base
    final stemPath = Path()
      ..moveTo(w * 0.88, h * 0.55) // base
      ..cubicTo(w * 0.95, h * 0.20, w * 0.65, h * 0.08, w * 0.52, h * 0.22);

    final brassStemPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB45309), Color(0xFFFDE68A), Color(0xFF78350F)],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(stemPath, brassStemPaint);

    // Lamp Base
    final baseRect = Rect.fromCenter(center: Offset(w * 0.88, h * 0.55), width: 22, height: 6);
    final basePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF78350F), Color(0xFFFBBF24), Color(0xFF451A03)],
      ).createShader(baseRect);
    canvas.drawRRect(RRect.fromRectAndRadius(baseRect, const Radius.circular(3)), basePaint);

    // Lamp Shade (flared brass bell hood)
    canvas.save();
    canvas.translate(w * 0.52, h * 0.22);
    canvas.rotate(-math.pi / 4.2);

    final hoodPath = Path()
      ..moveTo(-16, 0)
      ..cubicTo(-14, -14, 14, -14, 16, 0)
      ..close();

    final hoodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFEF3C7), Color(0xFFF59E0B), Color(0xFF78350F)],
      ).createShader(const Rect.fromLTWH(-16, -14, 32, 14));

    canvas.drawPath(hoodPath, hoodPaint);

    // Illuminated incandescent bulb
    final bulbPaint = Paint()
      ..color = const Color(0xFFFFFBEB)
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
    canvas.drawCircle(const Offset(0, 2), 4.5, bulbPaint);
    canvas.restore();

    // 3. Stack of Two Antique Books (Resting at bottom-right)
    _drawLeatherBook(
      canvas,
      origin: Offset(w * 0.40, h * 0.76),
      width: 65,
      height: 14,
      leatherColor: const Color(0xFF5B1612), // Crimson leather
      giltColor: const Color(0xFFFDE68A),
    );

    _drawLeatherBook(
      canvas,
      origin: Offset(w * 0.44, h * 0.63),
      width: 58,
      height: 13,
      leatherColor: const Color(0xFF78350F), // Tan hazel leather
      giltColor: const Color(0xFFFEF3C7),
      rotationAngle: -0.06,
    );
  }

  void _drawLeatherBook(
    Canvas canvas, {
    required Offset origin,
    required double width,
    required double height,
    required Color leatherColor,
    required Color giltColor,
    double rotationAngle = 0.0,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    if (rotationAngle != 0.0) canvas.rotate(rotationAngle);

    final bookRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height),
      const Radius.circular(3),
    );

    // Book Shadow
    final shadowPaint = Paint()
      ..color = const Color(0x35000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawRRect(bookRect.shift(const Offset(1, 2)), shadowPaint);

    // Book Cover Leather
    final leatherPaint = Paint()..color = leatherColor;
    canvas.drawRRect(bookRect, leatherPaint);

    // Gold Gilt Line on Spine
    final giltPaint = Paint()
      ..color = giltColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.0;
    canvas.drawLine(const Offset(8, 2), Offset(8, height - 2), giltPaint);
    canvas.drawLine(const Offset(11, 2), Offset(11, height - 2), giltPaint);

    // Pages edge on right
    final pagesPaint = Paint()..color = const Color(0xFFF5EBE1);
    canvas.drawRect(Rect.fromLTWH(width - 4, 2, 3, height - 4), pagesPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
