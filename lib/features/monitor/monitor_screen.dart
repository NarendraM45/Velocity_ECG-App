// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/live_ecg_card.dart';
import 'widgets/bpm_card.dart';
import 'widgets/security_card.dart';
import 'widgets/arrhythmia_card.dart';
import 'widgets/signal_card.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';
import '../breathing/breathing_guide_screen.dart';
import '../../core/services/mqtt_service.dart';
import '../../core/models/ecg_session.dart';
import '../../core/services/storage_service.dart';

class MonitorScreen extends ConsumerStatefulWidget {
  const MonitorScreen({super.key});

  @override
  ConsumerState<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends ConsumerState<MonitorScreen> {
  EcgSession? _currentSession;
  int _bpmSum = 0;
  int _bpmCount = 0;
  int _frameCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startNewSession();
    });
  }

  Future<void> _startNewSession() async {
    final storage = ref.read(storageServiceProvider);
    final session = EcgSession()
      ..startTime = DateTime.now()
      ..deviceId = "i2041"; // Use default device binding
    await storage.saveSession(session);
    if (mounted) {
      setState(() {
        _currentSession = session;
      });
    }
  }

  Future<void> _updateDatabase() async {
    if (_currentSession == null) return;
    _currentSession!.endTime = DateTime.now();
    if (_bpmCount > 0) {
      _currentSession!.avgBpm = _bpmSum / _bpmCount;
    }
    _currentSession!.framesProcessed = _frameCount;
    final storage = ref.read(storageServiceProvider);
    await storage.saveSession(_currentSession!);
  }

  @override
  void dispose() {
    _updateDatabase();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Collect telemetry for the active session
    ref.listen(vitalsStreamProvider, (prev, next) {
      if (next is AsyncData && next.value != null && _currentSession != null) {
        final frame = next.value!;
        _bpmSum += frame.bpm;
        _bpmCount++;
        _frameCount++;

        // Save 5Hz downsampled snippet only for first 5 seconds (125 frames at 25Hz origin)
        if (_frameCount <= 125 && _frameCount % 5 == 0) {
          _currentSession!.sampleWaveform = List.from(_currentSession!.sampleWaveform)..add(frame.rawValue.toInt());
          _currentSession!.trendlineData = List.from(_currentSession!.trendlineData)..add(frame.bpm.toDouble());
        }

        // Commit checkpoint to disk every 5 seconds
        if (_frameCount % 125 == 0) {
          _updateDatabase();
        }
      }
    });

    ref.listen(mlStreamProvider, (prev, next) {
      if (next is AsyncData && next.value != null && _currentSession != null) {
        final ml = next.value!;
        final c = ml.arrhythmia.toLowerCase();
        if (c != "normal" && c != "n") {
          _currentSession!.totalAnomalies++;
          _currentSession!.dominantArrhythmia = ml.arrhythmia;
        }
      }
    });
    final offlineBuffering = ref.watch(offlineBufferActiveProvider);
    final bufferedCount = ref.watch(bufferedFramesCountProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final statusColor = offlineBuffering ? AppTheme.warning : AppTheme.safe;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Hero(
              tag: 'app_logo',
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.secondary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.monitor_heart_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Live Monitor'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.self_improvement, color: AppTheme.primary),
            tooltip: 'HRV Coherence Training',
            onPressed: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => const BreathingGuideScreen(),
                  transitionDuration: const Duration(milliseconds: 600),
                  reverseTransitionDuration: const Duration(milliseconds: 400),
                  transitionsBuilder: (_, anim, __, child) {
                    final curved = CurvedAnimation(
                      parent: anim,
                      curve: Curves.easeOutCubic,
                    );
                    return FadeTransition(opacity: curved, child: child);
                  },
                ),
              );
            },
          ),
          // Animated status pill with smooth color tween
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                          boxShadow: [
                            BoxShadow(
                              color: statusColor.withValues(alpha: 0.6),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scaleXY(begin: 1.0, end: 1.4, duration: 800.ms),
                  const SizedBox(width: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 400),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                    child: Text(offlineBuffering ? 'BUFFERING' : 'LIVE'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Animated offline buffering banner
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          child: offlineBuffering
                              ? Container(
                                  width: double.infinity,
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.warning.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppTheme.warning.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Text(
                                    'Recording offline - $bufferedCount frames buffered',
                                    style: const TextStyle(color: AppTheme.warning),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        
                        // ECG waveform card: fixed height 340px, full width
                        const SizedBox(
                          height: 340,
                          child: LiveEcgCard(),
                        ),
                        const SizedBox(height: 16),
                        
                        // Heart Rate: full width
                        const BpmCard(),
                        const SizedBox(height: 16),
                        
                        // Arrhythmia ML: full width
                        const ArrhythmiaCard(),
                        const SizedBox(height: 16),
                        
                        // Signal and Security: stacked vertically
                        const SignalCard(),
                        const SizedBox(height: 16),
                        const SecurityCard(),
                        const SizedBox(height: 80), // bottom scroll padding
                      ],
                    ),
                  ),
                ),
                ],
              ),
            ),
            // Subtle scanline overlay for clinical aesthetic
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: isDark ? 0.03 : 0.015,
                  child: const _ScanlineOverlay(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanlineOverlay extends StatelessWidget {
  const _ScanlineOverlay();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ScanlinePainter(), size: Size.infinite);
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    const spacing = 4.0;
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
