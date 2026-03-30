import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';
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
  int _currentIndex = 0;
  
  double _lastReceivedValue = 2048.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      _currentIndex = (_currentIndex + 1) % _maxPoints;
      _ecgData[_currentIndex] = _lastReceivedValue; 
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

  @override
  Widget build(BuildContext context) {
    ref.listen(vitalsStreamProvider, (previous, next) {
      next.whenData((frame) {
         _lastReceivedValue = frame.rawValue.toDouble();
      });
    });

    final connectionState = ref.watch(mqttServiceProvider);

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
                  child: CustomPaint(
                    painter: EcgPainter(
                      data: _ecgData,
                      currentIndex: _currentIndex,
                      sweepWidth: 10,
                    ),
                    size: Size.infinite,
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
