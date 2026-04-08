// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/ecg_session.dart';
import '../../core/services/pdf_service.dart';
import '../export/fhir_export_service.dart';
import '../../shared/theme/app_theme.dart';

class HistoryDetailScreen extends ConsumerWidget {
  final EcgSession session;

  const HistoryDetailScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duration =
        session.endTime?.difference(session.startTime).inMinutes ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export PDF',
            onPressed: () => PdfExportService.generateAndPrintSession(session),
          ),
          IconButton(
            icon: const Icon(Icons.data_object),
            tooltip: 'Export FHIR R4',
            onPressed: () =>
                ref.read(fhirExportServiceProvider).shareObservation(session),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Hero card — continues from the list tile
            Hero(
              tag: 'session_hero_${session.id}',
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primary.withValues(alpha: 0.08),
                        AppTheme.secondary.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, AppTheme.secondary],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.monitor_heart_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        session.deviceId,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        session.startTime.toString().substring(0, 16),
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${duration}min recording',
                        style: TextStyle(
                          color: AppTheme.primary.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Stats grid with staggered animation
            _buildStatCard(
              context,
              'Mean BPM',
              session.avgBpm.toStringAsFixed(1),
              Icons.favorite,
              AppTheme.safe,
              0,
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              context,
              'Arrhythmia',
              session.dominantArrhythmia,
              Icons.analytics,
              AppTheme.primary,
              1,
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              context,
              'Security Drops',
              '${session.totalAnomalies}',
              Icons.shield,
              session.totalAnomalies > 0 ? AppTheme.warning : AppTheme.safe,
              2,
            ),
            const SizedBox(height: 28),

            // Export button
            SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.ios_share),
                    label: const Text(
                      'EXPORT CLINICAL PDF',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        PdfExportService.generateAndPrintSession(session),
                  ),
                )
                .animate()
                .fadeIn(delay: 450.ms, duration: 400.ms)
                .slideY(
                  begin: 0.2,
                  delay: 450.ms,
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    int index,
  ) {
    return Card(
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            title: Text(
              title,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            trailing: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(
          delay: Duration(milliseconds: 150 + index * 100),
          duration: 400.ms,
        )
        .slideX(
          begin: 0.08,
          delay: Duration(milliseconds: 150 + index * 100),
          duration: 400.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
