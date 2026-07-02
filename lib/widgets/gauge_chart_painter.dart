import 'package:flutter/material.dart';
import 'dart:math' as math;

class GaugeChartPainter extends CustomPainter {
  final double percentage; // 0-100 arası değer
  final Color startColor;
  final Color endColor;
  
  GaugeChartPainter({
    required this.percentage,
    this.startColor = Colors.red,
    this.endColor = Colors.green,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 25;
    
    // Arka plan yay (gri) - butt cap ile boşluk yok
    final backgroundPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.butt; // Boşluğu önlemek için butt
    
    final rect = Rect.fromCircle(center: center, radius: radius);
    
    canvas.drawArc(
      rect,
      math.pi * 0.75, // Başlangıç açısı (saat 7:30)
      math.pi * 1.5,  // Açı uzunluğu (270 derece)
      false,
      backgroundPaint,
    );
    
    // Gradient renkli yay (kırmızıdan yeşile) - segment segment çiz
    final sweepAngle = (percentage / 100) * math.pi * 1.5;
    
    // Gradient renklerini tanımla
    final colors = [
      const Color(0xFFE53E3E), // Kırmızı
      const Color(0xFFF6AD55), // Turuncu
      const Color(0xFFFBD38D), // Sarı
      const Color(0xFF68D391), // Açık yeşil
      const Color(0xFF38A169), // Yeşil
    ];
    
    // Yay boyunca gradient çizmek için segmentlere ayır
    final segments = 150; // Daha smooth gradient için segment sayısını artır
    final segmentAngle = sweepAngle / segments;
    
    for (int i = 0; i < segments; i++) {
      // Gradient progress hesaplama - percentage'a göre
      final progress = (i / segments) * (percentage / 100);
      final currentAngle = math.pi * 0.75 + (i * segmentAngle);
      
      // Renk interpolasyonu - 0-1 arası normalize et
      final normalizedProgress = progress * (100 / percentage);
      Color segmentColor;
      
      if (normalizedProgress < 0.25) {
        segmentColor = Color.lerp(colors[0], colors[1], normalizedProgress / 0.25)!;
      } else if (normalizedProgress < 0.5) {
        segmentColor = Color.lerp(colors[1], colors[2], (normalizedProgress - 0.25) / 0.25)!;
      } else if (normalizedProgress < 0.75) {
        segmentColor = Color.lerp(colors[2], colors[3], (normalizedProgress - 0.5) / 0.25)!;
      } else {
        segmentColor = Color.lerp(colors[3], colors[4], (normalizedProgress - 0.75) / 0.25)!;
      }
      
      final segmentPaint = Paint()
        ..color = segmentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.butt; // Boşluk olmaması için butt
      
      canvas.drawArc(
        rect,
        currentAngle,
        segmentAngle * 1.01, // Hafif overlap ile boşlukları kapat
        false,
        segmentPaint,
      );
    }
    
    // İç daire (background) - daha düzgün merkezleme
    final innerCirclePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(center, radius - 35, innerCirclePaint);
    
    // İç daire çerçevesi (opsiyonel)
    final innerCircleBorderPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawCircle(center, radius - 35, innerCircleBorderPaint);
    
    // Yüzde değeri - tam ortalanmış
    final percentageTextPainter = TextPainter(
      text: TextSpan(
        text: '${percentage.toInt()}%',
        style: const TextStyle(
          fontSize: 46,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3748),
          letterSpacing: -1.5,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    
    percentageTextPainter.layout();
    
    // Tam merkeze hizala
    final textOffset = Offset(
      center.dx - percentageTextPainter.width / 2,
      center.dy - percentageTextPainter.height / 2,
    );
    
    percentageTextPainter.paint(canvas, textOffset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

