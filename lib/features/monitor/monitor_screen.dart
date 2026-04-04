import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets/live_ecg_card.dart';
import 'widgets/bpm_card.dart';
import 'widgets/security_card.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';
import '../breathing/breathing_guide_screen.dart';

class MonitorScreen extends ConsumerWidget {
  const MonitorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineBuffering = ref.watch(offlineBufferActiveProvider);
    final bufferedCount = ref.watch(bufferedFramesCountProvider);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Hero(
              tag: 'app_logo',
              child: Container(
                width: 32, height: 32,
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
                child: const Icon(Icons.monitor_heart_rounded, color: Colors.white, size: 18),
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
                    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
                    return FadeTransition(opacity: curved, child: child);
                  },
                ),
              );
            },
          ),
          // Live pulse indicator
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: offlineBuffering ? AppTheme.warning : AppTheme.safe,
                    boxShadow: [
                      BoxShadow(
                        color: (offlineBuffering ? AppTheme.warning : AppTheme.safe)
                            .withValues(alpha: 0.6),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(begin: 1.0, end: 1.4, duration: 800.ms),
                const SizedBox(width: 6),
                Text(
                  offlineBuffering ? 'BUFFERING' : 'LIVE',
                  style: TextStyle(
                    color: offlineBuffering ? AppTheme.warning : AppTheme.safe,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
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
                  if (offlineBuffering)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                    ),
                  // ECG waveform — main visual, enters with a fade + slight scale
                  Expanded(
                    flex: 2,
                    child: const LiveEcgCard()
                        .animate()
                        .fadeIn(duration: 500.ms)
                        .scaleXY(begin: 0.98, end: 1.0, duration: 500.ms, curve: Curves.easeOutCubic),
                  ),
                  const SizedBox(height: 16),
                  // BPM + Security cards stagger in from left and right
                  Expanded(
                    flex: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: const BpmCard()
                              .animate()
                              .fadeIn(delay: 200.ms, duration: 500.ms)
                              .slideX(begin: -0.1, end: 0, delay: 200.ms, duration: 400.ms, curve: Curves.easeOutCubic),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: const SecurityCard()
                              .animate()
                              .fadeIn(delay: 350.ms, duration: 500.ms)
                              .slideX(begin: 0.1, end: 0, delay: 350.ms, duration: 400.ms, curve: Curves.easeOutCubic),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.03,
                  child: _ScanlineOverlay(),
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
    return CustomPaint(
      painter: _ScanlinePainter(),
      size: Size.infinite,
    );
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
