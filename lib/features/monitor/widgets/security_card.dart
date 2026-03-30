import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/providers/security_provider.dart';
import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';

class SecurityCard extends ConsumerWidget {
  const SecurityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boundDevice = ref.watch(boundDeviceIdProvider);
    final gapCount = ref.watch(seqGapCountProvider);
    final latency = ref.watch(latencyMsProvider);
    final mlAsync = ref.watch(mlStreamProvider);

    final mlStatus = mlAsync.when(
      data: (result) => result.arrhythmia,
      loading: () => 'Awaiting Model...',
      error: (_, __) => 'AI Offline',
    );
    final stressIdx = mlAsync.when(
      data: (result) => result.stressIndex.toStringAsFixed(1),
      loading: () => '-',
      error: (_, __) => '-',
    );

    final isSecure = gapCount == 0 && latency < 10;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with animated shield
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (isSecure ? AppTheme.safe : AppTheme.warning).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isSecure ? Icons.shield : Icons.shield_outlined,
                    color: isSecure ? AppTheme.safe : AppTheme.warning,
                    size: 16,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .shimmer(
                      delay: 2000.ms,
                      duration: 1500.ms,
                      color: (isSecure ? AppTheme.safe : AppTheme.warning).withValues(alpha: 0.2),
                    ),
                const SizedBox(width: 8),
                Text(
                  'INTEGRITY',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.textSecondary,
                        letterSpacing: 1.5,
                        fontSize: 10,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMetricRow('Device', boundDevice ?? 'Scanning...'),
            const SizedBox(height: 6),
            _buildMetricRow('Seq Drops', '$gapCount',
              color: gapCount == 0 ? AppTheme.safe : AppTheme.warning),
            const SizedBox(height: 6),
            _buildMetricRow('Latency', '$latency ms', 
              color: latency < 10 ? AppTheme.safe : AppTheme.primary),
            const SizedBox(height: 6),
            _buildMetricRow('ML', mlStatus,
              color: mlStatus == 'Normal' ? AppTheme.safe : AppTheme.primary),
            const SizedBox(height: 6),
            _buildMetricRow('Stress', stressIdx),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 11,
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            value,
            key: ValueKey(value),
            style: TextStyle(
              color: color ?? AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
