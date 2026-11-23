import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/wallet_payouts_data.dart';

class EarningsChartSection extends StatelessWidget {
  final List<EarningsDataPoint> points;

  const EarningsChartSection({
    super.key,
    this.points = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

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
                'Recent Periods',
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
                dataPoints: points,
                lineColor: colors.primary,
                fillColor: colors.primaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: points
                .map(
                  (p) => Text(
                    p.label,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class EarningsChartPainter extends CustomPainter {
  final List<EarningsDataPoint> dataPoints;
  final Color lineColor;
  final Color fillColor;

  const EarningsChartPainter({
    required this.dataPoints,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final maxAmount = dataPoints.fold<double>(
      1.0,
      (max, p) => p.amount > max ? p.amount : max,
    );

    final List<Offset> points = List.generate(dataPoints.length, (i) {
      final double dx =
          dataPoints.length == 1 ? 0.5 : i / (dataPoints.length - 1);
      final double normalized =
          maxAmount > 0 ? (dataPoints[i].amount / maxAmount) : 0.0;
      final double dy = 1.0 - (normalized * 0.80);
      return Offset(dx, dy.clamp(0.08, 0.95));
    });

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
        oldDelegate.fillColor != fillColor ||
        oldDelegate.dataPoints != dataPoints;
  }
}
