import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class EarningsChartSection extends StatelessWidget {
  const EarningsChartSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant.withAlpha(75)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Earning Trends',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'Last 7 Days',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 155,
            child: CustomPaint(
              painter: EarningsChartPainter(
                lineColor: colors.primary,
                fillColor: colors.primaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mon',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Tue',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Wed',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Thu',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Fri',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Sat',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
              Text(
                'Sun',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EarningsChartPainter extends CustomPainter {
  final Color lineColor;
  final Color fillColor;

  const EarningsChartPainter({
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      const Offset(0, 0.80),
      const Offset(0.16, 0.70),
      const Offset(0.33, 0.85),
      const Offset(0.50, 0.60),
      const Offset(0.66, 0.55),
      const Offset(0.83, 0.40),
      const Offset(1, 0.20),
    ];

    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final point = Offset(
        points[i].dx * size.width,
        points[i].dy * size.height,
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withValues(alpha: 0.35),
          fillColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant EarningsChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
