// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';

class EcgPainter extends CustomPainter {
  final List<double> data;
  final int currentIndex;
  final int sweepWidth;
  final Color? colorOverride;
  final Color? gridColorOverride;
  final Map<int, String>? annotations;
  final bool enableGlow;
  final double gridOpacity;
  final double pulseIntensity;

  EcgPainter({
    required this.data,
    required this.currentIndex,
    required this.sweepWidth,
    this.colorOverride,
    this.gridColorOverride,
    this.annotations,
    this.enableGlow = true,
    this.gridOpacity = 1.0,
    this.pulseIntensity = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    _drawGrid(canvas, size);

    final traceColor = colorOverride ?? const Color(0xFF00FF88);
    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final glowPaint = Paint()
      ..color = traceColor.withValues(alpha: 0.08)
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

    if (enableGlow) {
      canvas.drawPath(path, glowPaint);
    }

    if (colorOverride != null) {
      paint.color = colorOverride!;
    } else {
      paint.shader = const LinearGradient(
        colors: [Color(0xFF00FF88), Color(0xFF00D4FF)],
      ).createShader(Offset.zero & size);
    }
    canvas.drawPath(path, paint);

    // Leading dot with pulsing bloom
    if (currentIndex >= 0 &&
        currentIndex < data.length &&
        data[currentIndex] != 2048.0) {
      final headX = currentIndex * dx;
      final headY = mapY(data[currentIndex]);
      final pulse = pulseIntensity.clamp(0.5, 1.5);

      if (enableGlow) {
        // Pulsing outer glow
        canvas.drawCircle(
          Offset(headX, headY),
          10.0 * pulse,
          Paint()
            ..color = traceColor.withValues(alpha: 0.25 * pulse)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0),
        );
        canvas.drawCircle(
          Offset(headX, headY),
          6.0 * pulse,
          Paint()
            ..color = traceColor.withValues(alpha: 0.15 * pulse)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0),
        );
      }

      canvas.drawCircle(
        Offset(headX, headY),
        4.0,
        Paint()
          ..color = Colors.white
          ..maskFilter = enableGlow
              ? const MaskFilter.blur(BlurStyle.normal, 2.0)
              : null,
      );
    }

    // Draw annotations
    if (annotations != null && annotations!.isNotEmpty) {
      final textPainter = TextPainter(textDirection: TextDirection.ltr);
      annotations!.forEach((index, note) {
        final annX = index * dx;
        final annY = mapY(data[index]);
        final path = Path()
          ..moveTo(annX, annY - 10)
          ..lineTo(annX - 6, annY - 20)
          ..lineTo(annX + 6, annY - 20)
          ..close();
        canvas.drawPath(path, Paint()..color = AppTheme.warning);
        textPainter.text = TextSpan(
          text: note,
          style: const TextStyle(
            color: AppTheme.warning,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(annX - (textPainter.width / 2), annY - 35),
        );
      });
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = (gridColorOverride ?? AppTheme.gridLineMinor).withValues(
        alpha: gridOpacity * 0.5,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final majorPaint = Paint()
      ..color = (gridColorOverride ?? AppTheme.gridLineMajor).withValues(
        alpha: gridOpacity * 0.9,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double step = size.height / 10;

    for (int i = 0; i <= 10; i++) {
      final y = i * step;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % 5 == 0 ? majorPaint : minorPaint,
      );
    }
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant EcgPainter oldDelegate) {
    return oldDelegate.currentIndex != currentIndex ||
        oldDelegate.sweepWidth != sweepWidth ||
        oldDelegate.colorOverride != colorOverride ||
        oldDelegate.gridColorOverride != gridColorOverride ||
        oldDelegate.enableGlow != enableGlow ||
        oldDelegate.annotations != annotations ||
        oldDelegate.gridOpacity != gridOpacity ||
        oldDelegate.pulseIntensity != pulseIntensity;
  }
}
