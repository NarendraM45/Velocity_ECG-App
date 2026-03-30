import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';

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

    final safeBpm = bpm > 30 ? bpm : 60;
    final msPulse = (60000 / safeBpm).clamp(200, 2000).toInt();

    final isNormal = bpm >= 60 && bpm <= 100;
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Animated pulsing heart
                Icon(
                  Icons.favorite,
                  color: color,
                  size: 36,
                )
                    .animate(onPlay: (controller) => controller.repeat(), key: ValueKey(msPulse))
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
                const SizedBox(width: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(anim),
                      child: FadeTransition(opacity: anim, child: child),
                    );
                  },
                  child: Text(
                    bpm == 0 ? '--' : bpm.toString(),
                    key: ValueKey(bpm),
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    'BPM',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Status badge with animated color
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
