// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';

import '../shared/theme/app_theme.dart';

class EcgSparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final double lineWidth;

  EcgSparklinePainter({
    required this.data,
    this.color = AppTheme.primary,
    this.lineWidth = 1.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final path = Path();
    
    // We downsample or just map whatever data is provided to the width
    final double dx = size.width / (data.length > 1 ? data.length - 1 : 1);
    
    double mapY(double value) {
      // Find min and max in data to auto-scale the sparkline
      // If data is uniform or too small, use default bounds
      double maxVal = data.reduce((a, b) => a > b ? a : b);
      double minVal = data.reduce((a, b) => a < b ? a : b);
      
      if (maxVal == minVal) {
        maxVal += 100;
        minVal -= 100;
      }
      
      // Add a slight margin (10%) to top and bottom
      final range = maxVal - minVal;
      maxVal += range * 0.1;
      minVal -= range * 0.1;

      final normalized = (value - minVal) / (maxVal - minVal);
      return size.height - (normalized * size.height).clamp(0.0, size.height);
    }

    bool first = true;
    for (int i = 0; i < data.length; i++) {
      final x = i * dx;
      final y = mapY(data[i]);

      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant EcgSparklinePainter oldDelegate) {
    return oldDelegate.data != data || 
           oldDelegate.color != color || 
           oldDelegate.lineWidth != lineWidth;
  }
}
