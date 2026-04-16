// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/services/storage_service.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/ecg_sparkline_painter.dart';
import 'history_detail_screen.dart';
import '../anomaly/anomaly_replay_screen.dart';
import 'session_compare_screen.dart';
import '../export/qr_share_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  // Set to store selected sessions for Feature 4 logic
  final Set<int> _selectedSessionIds = {};

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedSessionIds.contains(id)) {
        _selectedSessionIds.remove(id);
      } else {
        if (_selectedSessionIds.length < 2) {
          _selectedSessionIds.add(id);
        }
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedSessionIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Clinical History'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primary,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textSecondary,
            tabs: [
              Tab(text: 'SESSIONS', icon: Icon(Icons.monitor_heart_outlined)),
              Tab(text: 'ANOMALIES', icon: Icon(Icons.warning_amber_rounded)),
            ],
          ),
          actions: [
            if (_selectedSessionIds.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              ),
            IconButton(
              icon: const Icon(Icons.qr_code_scanner),
              tooltip: 'Import Session QR',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QrShareScreen.scan()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: AppTheme.alert),
              tooltip: 'Clear All',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear All Data?'),
                    content: const Text(
                      'This will permanently delete all recorded sessions and anomaly clips.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(storageServiceProvider).clearAll();
                          ref.invalidate(sessionsListProvider);
                          ref.invalidate(anomalyClipsListProvider);
                          _clearSelection();
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: AppTheme.alert),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: TabBarView(
            physics: const BouncingScrollPhysics(),
            children: [
              _SessionsListView(
                selectedIds: _selectedSessionIds,
                onToggle: _toggleSelection,
              ),
              const _AnomalyClipsView(),
            ],
          ),
        ),
        floatingActionButton: _selectedSessionIds.length == 2
            ? FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SessionCompareScreen(
                        sessionIds: _selectedSessionIds.toList(),
                      ),
                    ),
                  );
                },
                backgroundColor: AppTheme.primary,
                icon: const Icon(Icons.compare_arrows),
                label: const Text('Compare Sessions'),
              ).animate().scale(duration: 200.ms, curve: Curves.easeOutBack)
            : null,
      ),
    );
  }
}

class _SessionsListView extends ConsumerWidget {
  final Set<int> selectedIds;
  final Function(int) onToggle;

  const _SessionsListView({required this.selectedIds, required this.onToggle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsListProvider);

    return sessionsAsync.when(
      data: (sessions) {
        if (sessions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                      width: 200,
                      height: 60,
                      child: CustomPaint(painter: _FlatlineEcgPainter()),
                    )
                    .animate()
                    .fadeIn(duration: 800.ms)
                    .scaleXY(
                      begin: 0.8,
                      end: 1.0,
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    ),
                const SizedBox(height: 24),
                const Text(
                  'No sessions recorded yet',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Start live monitoring to capture your first clinical timeline.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ).animate().fadeIn(delay: 350.ms),
              ],
            ),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final s = sessions[index];
            final duration = s.endTime?.difference(s.startTime).inMinutes ?? 0;
            final isSelected = selectedIds.contains(s.id);
            return Dismissible(
                  key: ValueKey('session_${s.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.alert.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: AppTheme.alert,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    return await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Session?'),
                            content: const Text(
                              'This action cannot be undone.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: AppTheme.alert),
                                ),
                              ),
                            ],
                          ),
                        ) ??
                        false;
                  },
                  onDismissed: (_) async {
                    final storage = ref.read(storageServiceProvider);
                    await storage.deleteSession(s.id);
                    ref.invalidate(sessionsListProvider);
                  },
                  child: Hero(
                    tag: 'session_hero_${s.id}',
                    child: Material(
                      type: MaterialType.transparency,
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: isSelected
                              ? const BorderSide(
                                  color: AppTheme.primary,
                                  width: 2,
                                )
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onLongPress: () => onToggle(s.id),
                          onTap: () {
                            if (selectedIds.isNotEmpty) {
                              onToggle(s.id);
                              return;
                            }
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) =>
                                    HistoryDetailScreen(session: s),
                                transitionDuration: const Duration(
                                  milliseconds: 500,
                                ),
                                reverseTransitionDuration: const Duration(
                                  milliseconds: 400,
                                ),
                                transitionsBuilder: (_, anim, __, child) {
                                  return FadeTransition(
                                    opacity: CurvedAnimation(
                                      parent: anim,
                                      curve: Curves.easeOutCubic,
                                    ),
                                    child: child,
                                  );
                                },
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppTheme.primary
                                        : AppTheme.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    isSelected
                                        ? Icons.check
                                        : Icons.monitor_heart_outlined,
                                    color: isSelected
                                        ? const Color(0xFF080C18)
                                        : AppTheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Device: ${s.deviceId}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${s.startTime.toString().substring(0, 16)} • ${duration}m | ${s.avgBpm.toStringAsFixed(1)} BPM',
                                        style: const TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          _buildChip(
                                            s.dominantArrhythmia,
                                            AppTheme.primary,
                                          ),
                                          const SizedBox(width: 6),
                                          _buildChip(
                                            '${s.totalAnomalies} drops',
                                            s.totalAnomalies > 0
                                                ? AppTheme.warning
                                                : AppTheme.safe,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (s.trendlineData.isNotEmpty)
                                  SizedBox(
                                    width: 80,
                                    height: 40,
                                    child: CustomPaint(
                                      painter: EcgSparklinePainter(
                                        data: s.trendlineData,
                                        color: s.totalAnomalies > 0
                                            ? AppTheme.warning
                                            : AppTheme.primary,
                                        lineWidth: 1.5,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              QrShareScreen.share(session: s),
                                        ),
                                      );
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.qr_code_2,
                                        size: 20,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: AppTheme.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: index * 60),
                  duration: 400.ms,
                )
                .slideX(
                  begin: 0.05,
                  duration: 300.ms,
                  curve: Curves.easeOutCubic,
                );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AnomalyClipsView extends ConsumerWidget {
  const _AnomalyClipsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anomaliesAsync = ref.watch(anomalyClipsListProvider);

    return anomaliesAsync.when(
      data: (clips) {
        if (clips.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppTheme.warning,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'No anomaly clips captured yet.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Clips auto-save when rhythm classification is not Normal.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.12),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          itemCount: clips.length,
          itemBuilder: (context, index) {
            final clip = clips[index];
            return Card(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.alert,
                    ),
                    title: Text(
                      clip.anomalyType,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.alert,
                      ),
                    ),
                    subtitle: Text(
                      '${clip.timestamp.toString().substring(0, 19)} • Peak BPM: ${clip.peakBpm}',
                    ),
                    trailing: const Icon(
                      Icons.play_circle_fill,
                      color: AppTheme.primary,
                      size: 32,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AnomalyReplayScreen(clip: clip),
                        ),
                      );
                    },
                  ),
                )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: index * 60),
                  duration: 400.ms,
                )
                .slideX(
                  begin: 0.05,
                  duration: 300.ms,
                  curve: Curves.easeOutCubic,
                );
          },
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class _FlatlineEcgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height / 2);
    // Draw a flatline with tiny PQRST deflections periodically
    double x = 0;
    while (x < size.width) {
      // Flat segment
      path.lineTo(x + size.width * 0.08, size.height / 2);
      // P wave
      path.quadraticBezierTo(
        x + size.width * 0.09,
        size.height * 0.3,
        x + size.width * 0.1,
        size.height / 2,
      );
      // QRS complex
      path.quadraticBezierTo(
        x + size.width * 0.105,
        size.height * 0.85,
        x + size.width * 0.11,
        size.height / 2,
      );
      path.lineTo(x + size.width * 0.115, size.height / 2);
      // T wave
      path.quadraticBezierTo(
        x + size.width * 0.125,
        size.height * 0.4,
        x + size.width * 0.135,
        size.height / 2,
      );
      // Return to flat
      path.lineTo(x + size.width * 0.2, size.height / 2);
      x += size.width * 0.2;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
