import 'package:flutter/material.dart';

class LineChartPainter extends CustomPainter {
  final List<int> data;
  final String metric;
  final Color lineColor;
  final Color fillColor;

  LineChartPainter({
    required this.data,
    required this.metric,
    this.lineColor = Colors.blue,
    this.fillColor = Colors.blue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || data.length < 2) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // withValues yerine standart withOpacity metodu kullanıldı
    final fillPaint = Paint()
      ..color = fillColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;

    // Aralık 0 ise, çizim için 1'lik bir aralık kullan
    final effectiveRange = range > 0 ? range.toDouble() : 1.0;

    final paddingLeft = 45.0; // Y ekseni için
    final paddingRight = 20.0;
    final paddingTop = 20.0;
    final paddingBottom = 20.0;

    final plotWidth = size.width - paddingLeft - paddingRight;
    final plotHeight = size.height - paddingTop - paddingBottom;

    final stepX = plotWidth / (data.length - 1);
    final stepY = plotHeight / effectiveRange;

    // Y ekseni değerlerini ve ızgarayı çiz
    _drawYAxisLabels(canvas, size, minValue, maxValue, paddingLeft, paddingTop, paddingBottom);

    // 1. Veri noktalarını hesapla
    List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final x = paddingLeft + i * stepX;
      // Normalleştirilmiş Y değeri
      final y = size.height - paddingBottom - (data[i] - minValue) * stepY;
      points.add(Offset(x, y));
    }

    // 2. Çizgi ve Dolgu Path'lerini oluştur (Cubic Bezier ile yumuşatma)

    // Başlangıç noktası
    path.moveTo(points.first.dx, points.first.dy);
    fillPath.moveTo(points.first.dx, size.height - paddingBottom);
    fillPath.lineTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];

      // Kontrol noktaları hesaplama (Smoothness için kritik)
      final controlPoint1X = p1.dx + (p2.dx - p1.dx) / 2;
      final controlPoint1Y = p1.dy;
      final controlPoint2X = p2.dx - (p2.dx - p1.dx) / 2;
      final controlPoint2Y = p2.dy;

      // Çizgi (Path)
      path.cubicTo(
        controlPoint1X, controlPoint1Y,
        controlPoint2X, controlPoint2Y,
        p2.dx, p2.dy,
      );

      // Dolgu (FillPath)
      fillPath.cubicTo(
        controlPoint1X, controlPoint1Y,
        controlPoint2X, controlPoint2Y,
        p2.dx, p2.dy,
      );
    }

    // Dolgu alanını tamamla
    fillPath.lineTo(points.last.dx, size.height - paddingBottom);
    fillPath.lineTo(points.first.dx, size.height - paddingBottom);
    fillPath.close();

    // Dolgu alanını çiz
    canvas.drawPath(fillPath, fillPaint);

    // Yumuşak çizgiyi çiz
    canvas.drawPath(path, paint);

    // *** Veri noktalarını çizen kısım kaldırıldı. ***
  }

  void _drawYAxisLabels(Canvas canvas, Size size, int minValue, int maxValue,
      double paddingLeft, double paddingTop, double paddingBottom) {
    const labelCount = 5;
    final range = maxValue - minValue;

    final effectiveRange = range > 0 ? range : 1;

    for (int i = 0; i < labelCount; i++) {
      final value = minValue + (range * i / (labelCount - 1)).round();
      final y = size.height - paddingBottom -
          ((value - minValue) / effectiveRange) * (size.height - paddingTop - paddingBottom);

      // Text painter
      final textPainter = TextPainter(
        text: TextSpan(
          text: value.toString(),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      // Y ekseni değerini çiz (sağa hizalı)
      textPainter.paint(
        canvas,
        Offset(paddingLeft - textPainter.width - 8, y - textPainter.height / 2),
      );

      // Yatay grid çizgisi (hafif)
      final gridPaint = Paint()
        ..color = Colors.grey.withValues(alpha: 0.2)
        ..strokeWidth = 1.0;

      canvas.drawLine(
        Offset(paddingLeft, y),
        Offset(size.width - 20, y),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}