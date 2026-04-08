// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../providers/ecg_annotation_providers.dart';
import '../services/ecg_annotation_service.dart';
import 'ecg_painter.dart';

class LiveEcgCard extends ConsumerStatefulWidget {
  const LiveEcgCard({super.key});

  @override
  ConsumerState<LiveEcgCard> createState() => _LiveEcgCardState();
}

class _LiveEcgCardState extends ConsumerState<LiveEcgCard>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;

  static const int _maxPoints = 300;
  static const int _sampleRateHz = 25; // ECG data arrives at 25 Hz
  final List<double> _ecgData = List.filled(_maxPoints, 2048.0);
  final List<DateTime> _ecgTimestamps = List.filled(
    _maxPoints,
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
  int _currentIndex = 0;

  double _lastReceivedValue = 2048.0;
  DateTime _lastReceivedAt = DateTime.now().toUtc();
  String _lastDeviceId = 'UNKNOWN';

  double _totalElapsedMs = 0;
  int _lastTickIndex = 0;

  double _gridOpacity = 0.0;
  double _pulseIntensity = 1.0;

  @override
  void initState() {
    super.initState();
    // Fade in grid on load
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _gridOpacity = 1.0);
    });
    _ticker = createTicker((elapsed) {
      if (!mounted) return;

      _totalElapsedMs = elapsed.inMicroseconds / 1000.0;

      final targetSamples = (_totalElapsedMs * 0.001 * _sampleRateHz).round();
      final delta = targetSamples - _lastTickIndex;

      if (delta > 0) {
        for (int step = 0; step < delta && step < _maxPoints; step++) {
          _currentIndex = (_currentIndex + 1) % _maxPoints;
          _ecgData[_currentIndex] = _lastReceivedValue;
          _ecgTimestamps[_currentIndex] = _lastReceivedAt;
          if ((_lastReceivedValue - 2048.0).abs() > 10) {
            _lastReceivedValue += (2048.0 - _lastReceivedValue) * 0.1;
          }
        }
        _lastTickIndex = targetSamples % (_maxPoints * 10);

        // Pulse intensity oscillates with the heart beat
        final ms = (_totalElapsedMs % 1000).abs();
        _pulseIntensity = 0.6 + 0.4 * ((ms / 1000.0) * 3.14159).abs();

        setState(() {});
      }
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  int _bufferIndexFromLocalX(double localX, double width) {
    if (width <= 0) return 0;
    final normalized = (localX / width).clamp(0.0, 1.0);
    return (normalized * (_maxPoints - 1)).round();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vitalsStreamProvider, (previous, next) {
      next.whenData((frame) {
        _lastReceivedValue = frame.rawValue.toDouble();
        _lastReceivedAt = frame.receivedAt;
        _lastDeviceId = frame.deviceId;
      });
    });

    final connectionState = ref.watch(mqttServiceProvider);
    final annStream = _lastDeviceId == 'UNKNOWN'
        ? const AsyncValue.data(<dynamic>[])
        : ref.watch(ecgRecentAnnotationsProvider(_lastDeviceId));

    final annotations =
        annStream.whenOrNull(
          data: (anns) {
            final map = <int, String>{};
            for (final ann in anns) {
              map[ann.bufferIndex] = ann.note;
            }
            return map;
          },
        ) ??
        {};

    return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.timeline,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'LIVE ECG',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: AppTheme.textPrimary,
                              ),
                        ),
                      ],
                    ),
                    _buildStatusIndicator(connectionState),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onTapDown: (details) {
                          final idx = _bufferIndexFromLocalX(
                            details.localPosition.dx,
                            constraints.maxWidth,
                          );
                          final ts = _ecgTimestamps[idx];
                          _showAddAnnotationDialog(
                            context: context,
                            idx: idx,
                            ts: ts,
                          );
                        },
                        child: CustomPaint(
                          painter: EcgPainter(
                            data: _ecgData,
                            currentIndex: _currentIndex,
                            sweepWidth: 10,
                            annotations: annotations,
                            enableGlow:
                                Theme.of(context).brightness !=
                                Brightness.light,
                            gridOpacity: _gridOpacity,
                            pulseIntensity: _pulseIntensity,
                          ),
                          size: Size.infinite,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Metrics strip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricChip('25 mm/s', Icons.speed),
                    _buildMetricChip('10 mm/mV', Icons.straighten),
                    _buildMetricChip('60 FPS', Icons.high_quality),
                  ],
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .scaleXY(
          begin: 0.98,
          end: 1.0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Future<void> _showAddAnnotationDialog({
    required BuildContext context,
    required int idx,
    required DateTime ts,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _EcgAnnotationDialog(
        deviceId: _lastDeviceId,
        idx: idx,
        ts: ts,
      ),
    );
  }

  Widget _buildMetricChip(String text, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(AsyncValue<MqttConnectionState> state) {
    final connected = state.valueOrNull == MqttConnectionState.connected;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (connected ? AppTheme.safe : AppTheme.warning).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (connected ? AppTheme.safe : AppTheme.warning).withValues(
            alpha: 0.3,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: connected ? AppTheme.safe : AppTheme.warning,
                  boxShadow: [
                    BoxShadow(
                      color: (connected ? AppTheme.safe : AppTheme.warning)
                          .withValues(alpha: 0.6),
                      blurRadius: 4,
                    ),
                  ],
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.8, end: 1.2, duration: 600.ms),
          const SizedBox(width: 6),
          Text(
            connected ? 'RX SECURE' : 'CONNECTING',
            style: TextStyle(
              color: connected ? AppTheme.safe : AppTheme.warning,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _EcgAnnotationDialog extends ConsumerStatefulWidget {
  const _EcgAnnotationDialog({
    required this.deviceId,
    required this.idx,
    required this.ts,
  });

  final String deviceId;
  final int idx;
  final DateTime ts;

  @override
  ConsumerState<_EcgAnnotationDialog> createState() =>
      _EcgAnnotationDialogState();
}

class _EcgAnnotationDialogState extends ConsumerState<_EcgAnnotationDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add ECG Annotation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Device: ${widget.deviceId}\nIndex: ${widget.idx}\nTime: ${widget.ts}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'e.g. patient moved, cough, electrode adjusted…',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            FocusManager.instance.primaryFocus?.unfocus();
            final navigator = Navigator.of(context, rootNavigator: true);
            final note = _ctrl.text.trim();
            if (note.isEmpty || widget.deviceId == 'UNKNOWN') {
              navigator.pop();
              return;
            }
            await ref.read(ecgAnnotationServiceProvider).addAnnotation(
              deviceId: widget.deviceId,
              timestamp: widget.ts,
              bufferIndex: widget.idx,
              note: note,
            );
            navigator.pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
