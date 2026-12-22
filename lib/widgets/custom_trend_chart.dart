import 'package:flutter/material.dart';

/// A custom canvas painter to draw smooth sensor trend graphs (e.g., Temperature, Engine heat)
/// without relying on external packages, ensuring lightweight, high-performance rendering.
class CustomTrendChart extends StatelessWidget {
  final List<double> dataPoints;
  final List<String> labels;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color gradientStartColor;
  final String yAxisUnit;

  const CustomTrendChart({
    super.key,
    required this.dataPoints,
    required this.labels,
    this.minY = 0,
    this.maxY = 12,
    this.lineColor = const Color(0xFF1E88E5),
    this.gradientStartColor = const Color(0x331E88E5),
    this.yAxisUnit = '°C',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 120,
          child: Row(
            children: [
              // Y-axis labels
              SizedBox(
                width: 28,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      maxY.toInt().toString(),
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                    Text(
                      ((maxY + minY) * 0.66).toInt().toString(),
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                    Text(
                      ((maxY + minY) * 0.33).toInt().toString(),
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                    Text(
                      minY.toInt().toString(),
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Chart Canvas
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _ChartPainter(
                    points: dataPoints,
                    minY: minY,
                    maxY: maxY,
                    lineColor: lineColor,
                    fillColor: gradientStartColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // X-axis timestamps
        Padding(
          padding: const EdgeInsets.only(left: 36, right: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: labels
                .map(
                  (label) => Text(
                    label,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> points;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color fillColor;

  _ChartPainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0).withValues(alpha: 0.6)
      ..strokeWidth = 1;

    // Draw horizontal guidelines
    for (int i = 0; i < 4; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double stepX = size.width / (points.length - 1);
    final List<Offset> offsets = [];

    for (int i = 0; i < points.length; i++) {
      final clampedVal = points[i].clamp(minY, maxY);
      final normalizedY = (clampedVal - minY) / (maxY - minY == 0 ? 1 : maxY - minY);
      final y = size.height - (normalizedY * size.height);
      final x = i * stepX;
      offsets.add(Offset(x, y));
    }

    // Path for gradient fill below line
    final fillPath = Path();
    fillPath.moveTo(0, size.height);
    fillPath.lineTo(offsets.first.dx, offsets.first.dy);

    for (int i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      fillPath.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p1.dx, p1.dy);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final gradientPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor,
          fillColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, gradientPaint);

    // Path for line
    final linePath = Path();
    linePath.moveTo(offsets.first.dx, offsets.first.dy);

    for (int i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      linePath.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p1.dx, p1.dy);
    }

    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    // Draw dots at points
    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;
    final dotWhitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final offset in offsets) {
      canvas.drawCircle(offset, 4.0, dotPaint);
      canvas.drawCircle(offset, 2.0, dotWhitePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => true;
}
