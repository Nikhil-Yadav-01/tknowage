import 'package:flutter/material.dart';

import '../membership_plans_screen.dart';

/// Delicate crest insignia with laurel wreath, crown, and open book
/// placed in the upper corner of each membership card.
class CardBookInsignia extends StatelessWidget {
  final MembershipPlanTier tier;

  const CardBookInsignia({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    final (crestColor, glowColor) = switch (tier) {
      MembershipPlanTier.silver => (const Color(0xFF64748B), const Color(0x33CBD5E1)),
      MembershipPlanTier.gold => (const Color(0xFF78350F), const Color(0x4DFBBF24)),
      MembershipPlanTier.platinum => (const Color(0xFF475569), const Color(0x3393C5FD)),
    };

    return SizedBox(
      width: 42,
      height: 42,
      child: CustomPaint(
        painter: _CardInsigniaPainter(crestColor: crestColor, glowColor: glowColor),
      ),
    );
  }
}

class _CardInsigniaPainter extends CustomPainter {
  final Color crestColor;
  final Color glowColor;

  _CardInsigniaPainter({required this.crestColor, required this.glowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);

    // Subtle background glow
    final glowPaint = Paint()
      ..color = glowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, 16, glowPaint);

    final strokePaint = Paint()
      ..color = crestColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    // Laurel branch curves (left and right)
    final leftLaurel = Path()
      ..moveTo(center.dx - 12, center.dy + 8)
      ..cubicTo(center.dx - 16, center.dy + 2, center.dx - 16, center.dy - 8, center.dx - 6, center.dy - 12);

    final rightLaurel = Path()
      ..moveTo(center.dx + 12, center.dy + 8)
      ..cubicTo(center.dx + 16, center.dy + 2, center.dx + 16, center.dy - 8, center.dx + 6, center.dy - 12);

    canvas.drawPath(leftLaurel, strokePaint);
    canvas.drawPath(rightLaurel, strokePaint);

    // Tiny crown on top
    final crownPath = Path()
      ..moveTo(center.dx - 6, center.dy - 8)
      ..lineTo(center.dx - 5, center.dy - 13)
      ..lineTo(center.dx, center.dy - 10)
      ..lineTo(center.dx + 5, center.dy - 13)
      ..lineTo(center.dx + 6, center.dy - 8)
      ..close();
    canvas.drawPath(crownPath, strokePaint);

    // Open book in center
    final bookPath = Path()
      ..moveTo(center.dx, center.dy - 2)
      ..quadraticBezierTo(center.dx - 4, center.dy - 5, center.dx - 8, center.dy - 4)
      ..lineTo(center.dx - 8, center.dy + 4)
      ..quadraticBezierTo(center.dx - 4, center.dy + 3, center.dx, center.dy + 6)
      ..quadraticBezierTo(center.dx + 4, center.dy + 3, center.dx + 8, center.dy + 4)
      ..lineTo(center.dx + 8, center.dy - 4)
      ..quadraticBezierTo(center.dx + 4, center.dy - 5, center.dx, center.dy - 2);

    canvas.drawPath(bookPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _CardInsigniaPainter oldDelegate) =>
      oldDelegate.crestColor != crestColor || oldDelegate.glowColor != glowColor;
}

/// A container wrapping plan cards with:
/// 1. A 2.8px thick metallic thread gradient border with bevel sheen.
/// 2. Multi-layered meshy liquid gradients.
class MetallicThreadBorderContainer extends StatelessWidget {
  final MembershipPlanTier tier;
  final Widget child;
  final double borderRadius;

  const MetallicThreadBorderContainer({
    super.key,
    required this.tier,
    required this.child,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final borderGradient = switch (tier) {
      MembershipPlanTier.silver => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFCBD5E1),
            Color(0xFFE2E8F0),
            Color(0xFF94A3B8),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
      MembershipPlanTier.gold => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFEF3C7),
            Color(0xFFB45309),
            Color(0xFFFDE68A),
            Color(0xFF78350F),
            Color(0xFFF59E0B),
          ],
          stops: [0.0, 0.22, 0.5, 0.75, 1.0],
        ),
      MembershipPlanTier.platinum => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFBAE6FD),
            Color(0xFFE2E8F0),
            Color(0xFFC084FC),
            Color(0xFFCBD5E1),
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
    };

    final baseGradient = switch (tier) {
      MembershipPlanTier.silver => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF1F5F9),
            Color(0xFFE2E8F0),
            Color(0xFFFFFFFF),
            Color(0xFFCBD5E1),
            Color(0xFF94A3B8),
          ],
          stops: [0.0, 0.22, 0.45, 0.7, 0.9, 1.0],
        ),
      MembershipPlanTier.gold => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFC98A29),
            Color(0xFFFBBF24),
            Color(0xFFFEF3C7),
            Color(0xFFB45309),
            Color(0xFFD97706),
          ],
          stops: [0.0, 0.22, 0.48, 0.76, 1.0],
        ),
      MembershipPlanTier.platinum => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE2E8F0),
            Color(0xFFCFFAFE),
            Color(0xFFFFFFFF),
            Color(0xFFBFDBFE),
            Color(0xFF94A3B8),
          ],
          stops: [0.0, 0.22, 0.5, 0.78, 1.0],
        ),
    };

    final shadowColor = switch (tier) {
      MembershipPlanTier.silver => const Color(0x1F000000),
      MembershipPlanTier.gold => const Color(0x45D97706),
      MembershipPlanTier.platinum => const Color(0x3594A3B8),
    };

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          const BoxShadow(
            color: Color(0x55FFFFFF),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _MetallicThreadBorderPainter(
          gradient: borderGradient,
          strokeWidth: 2.8,
          radius: borderRadius,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius - 1),
          child: Stack(
            children: [
              // 1. Base metallic gradient layer
              Container(decoration: BoxDecoration(gradient: baseGradient)),

              // 2. Meshy radiant highlight layer
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: tier == MembershipPlanTier.gold
                          ? const Alignment(0.3, -0.45)
                          : const Alignment(-0.35, -0.4),
                      radius: 0.85,
                      colors: [
                        tier == MembershipPlanTier.gold
                            ? const Color(0x55FDE68A)
                            : tier == MembershipPlanTier.platinum
                                ? const Color(0x4067E8F9)
                                : const Color(0x77FFFFFF),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Child card content
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _MetallicThreadBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;
  final double radius;

  _MetallicThreadBorderPainter({
    required this.gradient,
    required this.strokeWidth,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _MetallicThreadBorderPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth || oldDelegate.radius != radius;
}
