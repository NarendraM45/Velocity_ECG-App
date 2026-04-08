// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';

import '../../shared/theme/app_theme.dart';

class StatSummaryBar extends StatelessWidget {
  const StatSummaryBar({
    super.key,
    required this.avgSdnn,
    required this.avgRmssd,
    required this.bestDayLabel,
    required this.trendDirection,
  });

  final double avgSdnn;
  final double avgRmssd;
  final String bestDayLabel;
  final bool trendDirection;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip('Avg SDNN', '${avgSdnn.toStringAsFixed(1)} ms', AppTheme.primary),
        _chip('Avg RMSSD', '${avgRmssd.toStringAsFixed(1)} ms', AppTheme.alert),
        _chip('Best HRV Day', bestDayLabel, AppTheme.warning),
        _chip(
          'Trend',
          trendDirection ? '▲ Improving' : '▼ Down',
          trendDirection ? AppTheme.safe : AppTheme.alert,
        ),
      ],
    );
  }

  Widget _chip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
