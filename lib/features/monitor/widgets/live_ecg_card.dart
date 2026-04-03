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

class _LiveEcgCardState extends ConsumerState<LiveEcgCard> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  
  static const int _maxPoints = 300;
  final List<double> _ecgData = List.filled(_maxPoints, 2048.0);
  final List<DateTime> _ecgTimestamps = List.filled(
    _maxPoints,
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
  int _currentIndex = 0;
  
  double _lastReceivedValue = 2048.0;
  DateTime _lastReceivedAt = DateTime.now().toUtc();
  String _lastDeviceId = 'UNKNOWN';

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      _currentIndex = (_currentIndex + 1) % _maxPoints;
      _ecgData[_currentIndex] = _lastReceivedValue; 
      _ecgTimestamps[_currentIndex] = _lastReceivedAt;
      if ((_lastReceivedValue - 2048.0).abs() > 10) {
        _lastReceivedValue += (2048.0 - _lastReceivedValue) * 0.1;
      }
      // Minimal setState — only triggers CustomPaint repaint
      setState(() {});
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
                      child: const Icon(Icons.timeline, color: AppTheme.primary, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'LEAD II', 
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                _buildStatusIndicator(connectionState),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: RepaintBoundary(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final annotations = annStream.when(
                        data: (items) {
                          final map = <int, String>{};
                          for (final ann in items) {
                            int bestIdx = 0;
                            var bestDelta = const Duration(days: 99999);
                            for (var i = 0; i < _ecgTimestamps.length; i++) {
                              final d = (_ecgTimestamps[i].difference(ann.timestamp)).abs();
                              if (d < bestDelta) {
                                bestDelta = d;
                                bestIdx = i;
                              }
                            }
                            map[bestIdx] = ann.note;
                          }
                          return map;
                        },
                        loading: () => const <int, String>{},
                        error: (_, __) => const <int, String>{},
                      );

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onLongPressStart: (details) {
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
                            enableGlow: Theme.of(context).brightness != Brightness.light,
                          ),
                          size: Size.infinite,
                        ),
                      );
                    },
                  ),
                ),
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
    );
  }

  Future<void> _showAddAnnotationDialog({
    required BuildContext context,
    required int idx,
    required DateTime ts,
  }) async {
    final ctrl = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Add ECG Annotation'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Device: $_lastDeviceId\nIndex: $idx\nTime: $ts',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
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
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (saved != true) {
      ctrl.dispose();
      return;
    }

    final note = ctrl.text.trim();
    ctrl.dispose();
    if (note.isEmpty) return;
    if (_lastDeviceId == 'UNKNOWN') return;

    final svc = ref.read(ecgAnnotationServiceProvider);
    await svc.addAnnotation(
      deviceId: _lastDeviceId,
      timestamp: ts,
      bufferIndex: idx,
      note: note,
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
        color: (connected ? AppTheme.safe : AppTheme.warning).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (connected ? AppTheme.safe : AppTheme.warning).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6, height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: connected ? AppTheme.safe : AppTheme.warning,
              boxShadow: [
                BoxShadow(
                  color: (connected ? AppTheme.safe : AppTheme.warning).withValues(alpha: 0.6),
                  blurRadius: 4,
                )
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
