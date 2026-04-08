// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/ecg_session.dart';
import '../../core/services/storage_service.dart';
import '../../shared/theme/app_theme.dart';
import '../monitor/widgets/ecg_painter.dart';

class SessionCompareScreen extends ConsumerWidget {
  final List<int> sessionIds;

  const SessionCompareScreen({super.key, required this.sessionIds});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (sessionIds.length != 2) return const Scaffold(body: Center(child: Text("Invalid sessions")));

    final sessionsAsync = ref.watch(sessionsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Sessions'),
      ),
      body: sessionsAsync.when(
        data: (allSessions) {
          final s1 = allSessions.firstWhere((s) => s.id == sessionIds[0]);
          final s2 = allSessions.firstWhere((s) => s.id == sessionIds[1]);

          return Column(
            children: [
              Expanded(child: _buildSessionCanvas(context, s1, AppTheme.primary)),
              Container(height: 2, color: AppTheme.primary.withValues(alpha: 0.3)),
              Expanded(child: _buildSessionCanvas(context, s2, AppTheme.warning)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSessionCanvas(BuildContext context, EcgSession session, Color color) {
    // Determine bounds and points
    final data = session.trendlineData;
    if (data.isEmpty) return const Center(child: Text('No ECG data available'));

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: EcgPainter(
              data: data,
              currentIndex: -1,
              sweepWidth: 0,
              colorOverride: color,
              gridColorOverride: AppTheme.primary.withValues(alpha: 0.1),
            ),
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF080C18).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.startTime.toString().substring(0, 19),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Avg BPM: ${session.avgBpm.toInt()} • Drops: ${session.totalAnomalies}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
