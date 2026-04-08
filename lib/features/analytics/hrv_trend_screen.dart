// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/storage_service.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';
import 'hrv_analytics_service.dart';
import 'stat_summary_bar.dart';

class HrvTrendScreen extends ConsumerStatefulWidget {
  const HrvTrendScreen({super.key});

  @override
  ConsumerState<HrvTrendScreen> createState() => _HrvTrendScreenState();
}

class _HrvTrendScreenState extends ConsumerState<HrvTrendScreen> {
  Duration _selectedWindow = const Duration(days: 7);
  bool _showQualityOverlay = false;

  @override
  Widget build(BuildContext context) {
    final dataAsync = FutureBuilder<HrvTrendData>(
      future: ref
          .read(hrvAnalyticsServiceProvider)
          .loadTrendData(_selectedWindow),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }
        final data = snapshot.data!;
        return FutureBuilder(
          future: ref.read(storageServiceProvider).getUserBaseline(),
          builder: (context, baselineSnapshot) {
            final baseline = baselineSnapshot.data;
            final sessionsCount = data.sessions.length;
            if (baseline == null) {
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Complete 7 sessions to establish your personal baseline (${sessionsCount.clamp(0, 7)} / 7 sessions)',
                      style: const TextStyle(color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _buildCharts(data, null)),
                ],
              );
            }
            return _buildCharts(data, baseline);
          },
        );
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text('HRV Trends')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<Duration>(
                segments: const [
                  ButtonSegment(
                    value: Duration(days: 7),
                    label: Text('7 days'),
                  ),
                  ButtonSegment(
                    value: Duration(days: 30),
                    label: Text('30 days'),
                  ),
                  ButtonSegment(
                    value: Duration(days: 90),
                    label: Text('90 days'),
                  ),
                ],
                selected: {_selectedWindow},
                onSelectionChanged: (selection) {
                  setState(() => _selectedWindow = selection.first);
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Show connection quality overlay'),
                const Spacer(),
                Switch(
                  value: _showQualityOverlay,
                  onChanged: (value) =>
                      setState(() => _showQualityOverlay = value),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(child: dataAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildCharts(HrvTrendData data, dynamic baseline) {
    final avgSdnn = data.sessions.isEmpty
        ? 0.0
        : data.sessions
                  .map((session) => session.avgSdnn)
                  .reduce((a, b) => a + b) /
              data.sessions.length;
    final avgRmssd = data.sessions.isEmpty
        ? 0.0
        : data.sessions
                  .map((session) => session.avgRmssd)
                  .reduce((a, b) => a + b) /
              data.sessions.length;
    final best = data.sessions.isEmpty
        ? 'N/A'
        : data.sessions
              .reduce(
                (left, right) => left.avgSdnn > right.avgSdnn ? left : right,
              )
              .startTime
              .toLocal()
              .toString()
              .substring(0, 10);

    return Column(
      children: [
        StatSummaryBar(
          avgSdnn: avgSdnn,
          avgRmssd: avgRmssd,
          bestDayLabel: best,
          trendDirection: data.sdnnSpots.isEmpty
              ? true
              : data.sdnnSpots.last.y >= data.sdnnSpots.first.y,
        ),
        const SizedBox(height: 16),
        Expanded(
          child:
              _LineCard(
                    title: 'SDNN',
                    color: AppTheme.primary,
                    spots: data.sdnnSpots,
                    baselineValue: baseline?.sdnnBaseline as double?,
                    qualityOverlay: _showQualityOverlay
                        ? ref.watch(connectionQualityStateProvider).qualityScore
                        : null,
                  )
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 500.ms)
                  .slideY(begin: 0.1, curve: Curves.easeOutCubic),
        ),
        const SizedBox(height: 16),
        Expanded(
          child:
              _LineCard(
                    title: 'RMSSD',
                    color: AppTheme.alert,
                    spots: data.rmssdSpots,
                    baselineValue: baseline?.rmssdBaseline as double?,
                    qualityOverlay: _showQualityOverlay
                        ? ref.watch(connectionQualityStateProvider).qualityScore
                        : null,
                  )
                  .animate()
                  .fadeIn(delay: 250.ms, duration: 500.ms)
                  .slideY(begin: 0.1, curve: Curves.easeOutCubic),
        ),
      ],
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.title,
    required this.color,
    required this.spots,
    required this.baselineValue,
    required this.qualityOverlay,
  });

  final String title;
  final Color color;
  final List<FlSpot> spots;
  final double? baselineValue;
  final double? qualityOverlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: const FlTitlesData(show: true),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    dotData: const FlDotData(show: true),
                  ),
                ],
                extraLinesData: baselineValue == null
                    ? const ExtraLinesData()
                    : ExtraLinesData(
                        horizontalLines: [
                          HorizontalLine(
                            y: baselineValue!,
                            color: AppTheme.warning,
                            dashArray: [4, 4],
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (qualityOverlay != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(
                value: qualityOverlay! / 100,
                color: AppTheme.safe,
                backgroundColor: AppTheme.textSecondary.withValues(alpha: 0.2),
              ),
            ),
        ],
      ),
    );
  }
}
