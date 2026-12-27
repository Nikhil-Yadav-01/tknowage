import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/wallet_payouts_data.dart';

class EarningsChartSection extends StatelessWidget {
  final List<EarningsDataPoint> points;
  final String? periodLabel;

  const EarningsChartSection({
    super.key,
    this.points = const [],
    this.periodLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final subtitle = (periodLabel?.trim().isNotEmpty == true)
        ? periodLabel!.trim()
        : 'Recent Periods';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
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
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 168,
            child: CustomPaint(
              painter: EarningsChartPainter(
                dataPoints: points,
                lineColor: colors.primary,
                fillColor: colors.primaryContainer,
                labelColor: colors.onSurface,
                haloColor: colors.surface,
                baselineColor: colors.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: points.length == 1
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: points
                .map(
                  (p) => Text(
                    p.label,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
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
  final Color labelColor;
  final Color haloColor;
  final Color baselineColor;

  const EarningsChartPainter({
    required this.dataPoints,
    required this.lineColor,
    required this.fillColor,
    required this.labelColor,
    required this.haloColor,
    required this.baselineColor,
  });

  String _formatAmount(double amount) =>
      amount == amount.roundToDouble()
          ? '₹${amount.toInt()}'
          : '₹${amount.toStringAsFixed(2)}';

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    const double padX = 24.0;
    const double padTop = 28.0;
    const double padBottom = 8.0;
    final double usableW = (size.width - padX * 2).clamp(1.0, double.infinity);
    final double usableH =
        (size.height - padTop - padBottom).clamp(1.0, double.infinity);
    final double baselineY = size.height - padBottom;

    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    final maxAmount = dataPoints.fold<double>(
      1.0,
      (max, p) => p.amount > max ? p.amount : max,
    );

    final List<Offset> points = List.generate(dataPoints.length, (i) {
      final double x = dataPoints.length == 1
          ? size.width / 2
          : padX + (i / (dataPoints.length - 1)) * usableW;
      final double normalized =
          maxAmount > 0 ? (dataPoints[i].amount / maxAmount) : 0.0;
      final double y = dataPoints.length == 1
          ? padTop + usableH * 0.35
          : baselineY - (normalized * usableH);
      return Offset(x, y.clamp(padTop, baselineY));
    });

    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      final fillPath = Path.from(path)
        ..lineTo(points.last.dx, baselineY)
        ..lineTo(points.first.dx, baselineY)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor.withValues(alpha: 0.35),
            fillColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, padTop, size.width, usableH));
      canvas.drawPath(fillPath, fillPaint);

      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
    } else {
      final single = points.first;
      canvas.drawLine(
        Offset(single.dx, single.dy),
        Offset(single.dx, baselineY),
        Paint()
          ..color = lineColor.withValues(alpha: 0.25)
          ..strokeWidth = 2,
      );
    }

    final haloPaint = Paint()..color = haloColor;
    final dotPaint = Paint()..color = lineColor;
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 7, haloPaint);
      canvas.drawCircle(p, 4.5, dotPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: _formatAmount(dataPoints[i].amount),
          style: TextStyle(
            color: labelColor,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelX = (p.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      final labelY = (p.dy - tp.height - 9).clamp(0.0, size.height - tp.height);
      tp.paint(canvas, Offset(labelX, labelY));
    }
  }

  @override
  bool shouldRepaint(covariant EarningsChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.haloColor != haloColor ||
        oldDelegate.baselineColor != baselineColor ||
        oldDelegate.dataPoints != dataPoints;
  }
}
