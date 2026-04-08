// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/ecg_session.dart';
import '../../core/services/storage_service.dart';

class HrvTrendData {
  HrvTrendData({
    required this.sessions,
    required this.sdnnSpots,
    required this.rmssdSpots,
    required this.dateLabels,
  });

  final List<EcgSession> sessions;
  final List<FlSpot> sdnnSpots;
  final List<FlSpot> rmssdSpots;
  final List<DateTime> dateLabels;
}

class HrvAnalyticsService {
  HrvAnalyticsService(this.ref);

  final Ref ref;

  Future<HrvTrendData> loadTrendData(Duration duration) async {
    final now = DateTime.now().toUtc();
    final from = now.subtract(duration);
    final sessions =
        await ref.read(storageServiceProvider).getSessionsInRange(from, now);

    final smoothedSdnn = _rollingAverage(
      sessions.map((session) => session.avgSdnn).toList(),
    );
    final smoothedRmssd = _rollingAverage(
      sessions.map((session) => session.avgRmssd).toList(),
    );

    return HrvTrendData(
      sessions: sessions,
      sdnnSpots: List<FlSpot>.generate(
        sessions.length,
        (index) => FlSpot(index.toDouble(), smoothedSdnn[index]),
      ),
      rmssdSpots: List<FlSpot>.generate(
        sessions.length,
        (index) => FlSpot(index.toDouble(), smoothedRmssd[index]),
      ),
      dateLabels: sessions.map((session) => session.startTime).toList(),
    );
  }

  List<double> _rollingAverage(List<double> values) {
    if (values.isEmpty) return values;
    return List<double>.generate(values.length, (index) {
      final start = index - 2 < 0 ? 0 : index - 2;
      final window = values.sublist(start, index + 1);
      return window.reduce((a, b) => a + b) / window.length;
    });
  }
}

final hrvAnalyticsServiceProvider = Provider<HrvAnalyticsService>((ref) {
  return HrvAnalyticsService(ref);
});
