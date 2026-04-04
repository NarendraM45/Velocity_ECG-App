import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/services/storage_service.dart';
import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../widgets/odometer_widget.dart';

class BpmCard extends ConsumerWidget {
  const BpmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitalsAsync = ref.watch(vitalsStreamProvider);

    final int bpm = vitalsAsync.when(
      data: (frame) => frame.bpm,
      loading: () => 0,
      error: (_, __) => 0,
    );
    final baseline = ref.watch(userBaselineProvider).valueOrNull;

    final safeBpm = bpm > 30 ? bpm : 60;
    final msPulse = (60000 / safeBpm).clamp(200, 2000).toInt();

    final lower = baseline?.isCalibrated == true
        ? (baseline!.restingHR * 0.8).round()
        : 60;
    final upper = baseline?.isCalibrated == true
        ? (baseline!.restingHR * 1.2).round()
        : 100;
    final isNormal = bpm >= lower && bpm <= upper;
    final color = bpm == 0 ? AppTheme.textSecondary : (isNormal ? AppTheme.safe : AppTheme.warning);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.favorite_border, color: AppTheme.textSecondary, size: 14),
                ),
                const SizedBox(width: 6),
                Text(
                  'HEART RATE',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.textSecondary,
                        letterSpacing: 2,
                        fontSize: 10,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The Calm Zone Sweep Arc
                      SizedBox(
                        width: 140,
                        height: 140,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: bpm.toDouble()),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return CustomPaint(
                              painter: _CalmZoneArcPainter(
                                bpm: value,
                                color: color,
                                enableGlow: Theme.of(context).brightness != Brightness.light,
                              ),
                            );
                          },
                        ),
                      ),
                      // Constrain the row to the arc size so it centers cleanly
                      SizedBox(
                        width: 140, 
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              width: 32,
                              alignment: Alignment.centerRight,
                              child: Icon(Icons.favorite, color: color, size: 28)
                                  .animate(onPlay: (c) => c.repeat())
                                  .scale(
                                    duration: Duration(milliseconds: msPulse ~/ 2),
                                    begin: const Offset(1.0, 1.0),
                                    end: const Offset(1.25, 1.25),
                                    curve: Curves.easeOut,
                                  )
                                  .then()
                                  .scale(
                                    duration: Duration(milliseconds: msPulse ~/ 2),
                                    begin: const Offset(1.25, 1.25),
                                    end: const Offset(1.0, 1.0),
                                    curve: Curves.easeIn,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 58,
                              alignment: Alignment.bottomLeft,
                              child: bpm == 0
                                  ? Text(
                                      '--',
                                      maxLines: 1,
                                      overflow: TextOverflow.visible,
                                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurface,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    )
                                  : OdometerWidget(
                                      value: bpm,
                                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurface,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                            ),
                            Container(
                              width: 30,
                              alignment: Alignment.bottomLeft,
                              padding: const EdgeInsets.only(bottom: 6.0),
                              child: Text(
                                'BPM',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  bpm == 0 ? 'WAITING' : (isNormal ? 'NORMAL SINUS' : 'ABNORMAL'),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

class _CalmZoneArcPainter extends CustomPainter {
  final double bpm;
  final Color color;
  final bool enableGlow;

  _CalmZoneArcPainter({
    required this.bpm,
    required this.color,
    required this.enableGlow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);

    // Draw background track (270 degrees)
    final trackPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    // Start angle: bottom-leftish (-225 degrees)
    // Sweep: 270 degrees
    const startAngle = 135 * (pi / 180);
    const sweepAngle = 270 * (pi / 180);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Draw active arc
    if (bpm > 0) {
      final activePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = enableGlow ? const MaskFilter.blur(BlurStyle.solid, 2) : null;

      // Max scale at 200 BPM
      final fraction = (bpm / 200).clamp(0.0, 1.0);
      final activeSweep = sweepAngle * fraction;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalmZoneArcPainter oldDelegate) {
    return oldDelegate.bpm != bpm ||
        oldDelegate.color != color ||
        oldDelegate.enableGlow != enableGlow;
  }
}
