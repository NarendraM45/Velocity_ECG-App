// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/security_provider.dart';
import '../../../providers/app_state_providers.dart';
import '../../../shared/theme/app_theme.dart';

class SecurityCard extends ConsumerWidget {
  const SecurityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tlsVerified = ref.watch(tlsVerifiedProvider);
    final deviceAttested = ref.watch(deviceAttestedProvider);
    final replayActive = ref.watch(replayGuardActiveProvider);
    final blockedPackets = ref.watch(blockedPacketsProvider);
    final sessionKeyStartedAt = ref.watch(sessionKeyStartedAtProvider);
    final quality = ref.watch(connectionQualityStateProvider);
    final attestationDev = ref.watch(attestationDevelopmentModeProvider);
    final gapCount = ref.watch(seqGapCountProvider);

    final keyAgeMinutes = sessionKeyStartedAt == null
        ? 0
        : DateTime.now().toUtc().difference(sessionKeyStartedAt).inMinutes;

    return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/settings/security-audit'),
          child: Card(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'SECURITY MODEL',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    letterSpacing: 1.4,
                                    fontSize: 10,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _QualityBadge(score: quality.qualityScore),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _StatusRow(
                            label: 'Layer 0: ESP32 eFuse',
                            status: attestationDev
                                ? '[DEV]'
                                : (deviceAttested ? '[OK]' : '[X]'),
                            color: attestationDev
                                ? AppTheme.warning
                                : (deviceAttested
                                      ? AppTheme.safe
                                      : AppTheme.alert),
                          ),
                          _StatusRow(
                            label: 'Layer 1: TLS 1.3',
                            status: tlsVerified ? '[OK]' : '[X]',
                            color: tlsVerified ? AppTheme.safe : AppTheme.alert,
                          ),
                          _StatusRow(
                            label: 'Layer 2: AES-256-GCM',
                            status: sessionKeyStartedAt == null
                                ? '[X]'
                                : '[OK]',
                            color: sessionKeyStartedAt == null
                                ? AppTheme.alert
                                : AppTheme.safe,
                          ),
                          _StatusRow(
                            label: 'Replay Guard',
                            status: replayActive ? '[OK]' : '[X]',
                            color: replayActive
                                ? AppTheme.safe
                                : AppTheme.alert,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Key Age: $keyAgeMinutes min',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _MetricCell(
                                  label: 'Latency',
                                  value:
                                      '${quality.latencyMs.toStringAsFixed(1)} ms',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _MetricCell(
                                  label: 'Jitter',
                                  value:
                                      '${quality.jitterMs.toStringAsFixed(1)} ms',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _MetricCell(
                                  label: 'Packet Loss',
                                  value:
                                      '${quality.packetLossPercent.toStringAsFixed(1)}%',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _MetricCell(
                                  label: 'Throughput',
                                  value:
                                      '${quality.throughputPerSecond.toStringAsFixed(1)} msg/s',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _MetricCell(
                                  label: 'Blocked',
                                  value: '$blockedPackets',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _MetricCell(
                                  label: 'Seq Drops',
                                  value: '$gapCount',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        )
        .animate()
        .fadeIn(delay: 350.ms, duration: 500.ms)
        .slideX(
          begin: 0.1,
          end: 0,
          delay: 350.ms,
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.status,
    required this.color,
  });

  final String label;
  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: color, fontSize: 12)),
          ),
          Text(
            status,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _QualityBadge extends StatelessWidget {
  const _QualityBadge({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    final color = score > 80
        ? AppTheme.safe
        : score >= 50
        ? AppTheme.warning
        : AppTheme.alert;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Q ${score.toStringAsFixed(0)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
