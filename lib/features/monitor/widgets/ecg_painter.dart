import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';

class EcgPainter extends CustomPainter {
  final List<double> data;
  final int currentIndex;
  final int sweepWidth; 
  final Color? colorOverride;
  final Color? gridColorOverride;

  EcgPainter({
    required this.data,
    required this.currentIndex,
    required this.sweepWidth,
    this.colorOverride,
    this.gridColorOverride,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    _drawGrid(canvas, size);

    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Glow effect under the trace
    final glowPaint = Paint()
      ..color = (colorOverride ?? const Color(0xFF00FF88)).withValues(alpha: 0.08)
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0)
      ..isAntiAlias = true;

    final path = Path();
    final double dx = size.width / data.length;
    
    double mapY(double value) {
      const minVal = 1000.0;
      const maxVal = 3000.0;
      final normalized = (value - minVal) / (maxVal - minVal);
      return size.height - (normalized * size.height).clamp(0.0, size.height);
    }

    bool first = true;
    for (int i = 0; i < data.length; i++) {
      if (i > currentIndex - sweepWidth && i <= currentIndex) {
         first = true;
         continue;
      }

      final x = i * dx;
      final y = mapY(data[i]);

      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    // Draw glow first, then the crisp line on top
    canvas.drawPath(path, glowPaint);

    // Gradient along the trace using a shader, or a solid color if overridden
    if (colorOverride != null) {
      paint.color = colorOverride!;
    } else {
      paint.shader = const LinearGradient(
        colors: [Color(0xFF00FF88), Color(0xFF00D4FF)],
      ).createShader(Offset.zero & size);
    }
    canvas.drawPath(path, paint);

    // Leading dot with bloom
    if (currentIndex >= 0 && currentIndex < data.length && data[currentIndex] != 2048.0) {
      final headX = currentIndex * dx;
      final headY = mapY(data[currentIndex]);

      // Outer glow
      canvas.drawCircle(
        Offset(headX, headY),
        8.0,
        Paint()
          ..color = (colorOverride ?? const Color(0xFF00FF88)).withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0),
      );

      // Inner bright dot
      canvas.drawCircle(
        Offset(headX, headY),
        3.5,
        Paint()
          ..color = Colors.white
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = gridColorOverride != null 
          ? gridColorOverride!.withValues(alpha: 0.5)
          : AppTheme.gridLineMinor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final majorPaint = Paint()
      ..color = gridColorOverride ?? AppTheme.gridLineMajor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double step = size.height / 10;
    
    for (int i = 0; i <= 10; i++) {
      final y = i * step;
      canvas.drawLine(
        Offset(0, y), Offset(size.width, y),
        i % 5 == 0 ? majorPaint : minorPaint,
      );
    }
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EcgPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex;
  }
}
