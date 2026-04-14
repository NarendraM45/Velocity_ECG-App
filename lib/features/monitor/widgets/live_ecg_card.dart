// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';


class LiveEcgCard extends ConsumerStatefulWidget {
  const LiveEcgCard({super.key});

  @override
  ConsumerState<LiveEcgCard> createState() => _LiveEcgCardState();
}

class _LiveEcgCardState extends ConsumerState<LiveEcgCard> {
  static const int _maxPoints = 125; // 5 seconds at 25 Hz
  final List<FlSpot> _spots = [];
  double _currentTime = 0.0;
  
  bool _leadsOff = false;
  String _lastDeviceId = 'UNKNOWN';

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _maxPoints; i++) {
      _spots.add(FlSpot(i.toDouble(), 2048.0));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vitalsStreamProvider, (previous, next) {
      next.whenData((frame) {
        _leadsOff = frame.leadsOff;
        _lastDeviceId = frame.deviceId;
        setState(() {
          _currentTime += 1.0;
          _spots.add(FlSpot(_currentTime, frame.rawValue.toDouble()));
          if (_spots.length > _maxPoints) {
            _spots.removeAt(0);
          }
        });
      });
    });

    final statusAsync = ref.watch(statusStreamProvider);
    final isOnline = statusAsync.when(
      data: (s) => s.status == 'online',
      loading: () => false,
      error: (_, __) => false,
    );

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
                    _buildStatusIndicator(isOnline),
                  ],
                ),
                if (_leadsOff) 
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.alert.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('LEADS OFF WARNING - Check Electrodes', style: TextStyle(color: AppTheme.alert, fontWeight: FontWeight.bold), textAlign: TextAlign.center,),
                  ),
                const SizedBox(height: 12),
                Expanded(
                  child: RepaintBoundary(
                    child: LineChart(
                    LineChartData(
                      gridData: FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _spots,
                          isCurved: false,
                          color: AppTheme.primary,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: FlDotData(show: false),
                        ),
                      ],
                      minY: 0,
                      maxY: 4095,
                      minX: _spots.isNotEmpty ? _spots.first.x : 0,
                      maxX: _spots.isNotEmpty ? _spots.last.x : _maxPoints.toDouble(),
                    ),
                    duration: const Duration(milliseconds: 0),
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

  Widget _buildStatusIndicator(bool isOnline) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isOnline ? AppTheme.safe : AppTheme.warning).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isOnline ? AppTheme.safe : AppTheme.warning).withValues(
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
                  color: isOnline ? AppTheme.safe : AppTheme.warning,
                  boxShadow: [
                    BoxShadow(
                      color: (isOnline ? AppTheme.safe : AppTheme.warning)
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
            isOnline ? 'ONLINE' : 'OFFLINE',
            style: TextStyle(
              color: isOnline ? AppTheme.safe : AppTheme.warning,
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
