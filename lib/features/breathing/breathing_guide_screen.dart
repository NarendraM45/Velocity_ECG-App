// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/models/ml_result.dart';
import '../../core/services/mqtt_service.dart';
import '../../shared/theme/app_theme.dart';

class BreathingGuideScreen extends ConsumerStatefulWidget {
  const BreathingGuideScreen({super.key});

  @override
  ConsumerState<BreathingGuideScreen> createState() =>
      _BreathingGuideScreenState();
}

enum BreathPhase { inhale, holdOut, exhale, holdIn }

class _BreathingGuideScreenState extends ConsumerState<BreathingGuideScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  BreathPhase _phase = BreathPhase.inhale;
  String _instructionText = "Inhale...";

  double _coherenceScore = 0.0;
  final List<double> _rmssdBuffer = [];
  ProviderSubscription<AsyncValue<MLResult>>? _mlSub;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _controller.addListener(_updatePhase);
    _controller.repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mlSub = ref.listenManual<AsyncValue<MLResult>>(mlStreamProvider, (
        _,
        next,
      ) {
        next.whenData((result) {
          if (!mounted) return;

          setState(() {
            _rmssdBuffer.add(result.rmssd);
            if (_rmssdBuffer.length > 10) _rmssdBuffer.removeAt(0);

            if (_rmssdBuffer.isNotEmpty) {
              final avgRmssd =
                  _rmssdBuffer.reduce((a, b) => a + b) / _rmssdBuffer.length;
              _coherenceScore = ((avgRmssd - 10) / 50 * 100).clamp(0.0, 100.0);
            }
          });
        });
      });
    });
  }

  void _updatePhase() {
    final t = _controller.value;

    BreathPhase nextPhase;
    String nextText;

    if (t < 4 / 12) {
      nextPhase = BreathPhase.inhale;
      nextText = "Inhale Deeply";
    } else if (t < 5 / 12) {
      nextPhase = BreathPhase.holdIn;
      nextText = "Hold";
    } else if (t < 11 / 12) {
      nextPhase = BreathPhase.exhale;
      nextText = "Exhale Slowly";
    } else {
      nextPhase = BreathPhase.holdOut;
      nextText = "Hold";
    }

    if (nextPhase != _phase) {
      setState(() {
        _phase = nextPhase;
        _instructionText = nextText;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _mlSub?.close();
    super.dispose();
  }

  double get _currentScale {
    final t = _controller.value;
    if (t < 4 / 12) return 1.0 + (t / (4 / 12));
    if (t < 5 / 12) return 2.0;
    if (t < 11 / 12) return 2.0 - ((t - 5 / 12) / (6 / 12));
    return 1.0;
  }

  Color _getPhaseColor() {
    switch (_phase) {
      case BreathPhase.inhale:
        return AppTheme.primary;
      case BreathPhase.holdIn:
        return const Color(0xFF00D4FF);
      case BreathPhase.exhale:
        return const Color(0xFF00D68F);
      case BreathPhase.holdOut:
        return const Color(0xFF6B8FA8);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coherence Training')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Coherence Score',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 4),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: _coherenceScore),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => Text(
                          value.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: _coherenceScore > 60
                                ? AppTheme.safe
                                : AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0.6,
                      end: _coherenceScore / 100,
                    ),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, value, _) => Icon(
                      Icons.psychology,
                      size: 40,
                      color: Color.lerp(
                        AppTheme.primary,
                        AppTheme.safe,
                        value,
                      )!,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),

            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: _getPhaseColor()),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, color, _) {
                        final phaseColor = color ?? AppTheme.primary;
                        return Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: phaseColor.withValues(alpha: 0.2),
                            border: Border.all(color: phaseColor, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: phaseColor.withValues(alpha: 0.4),
                                blurRadius: 30 * _currentScale,
                                spreadRadius: 10 * _currentScale,
                              ),
                            ],
                          ),
                          transform: Matrix4.diagonal3Values(
                            _currentScale,
                            _currentScale,
                            1,
                          ),
                          transformAlignment: Alignment.center,
                          child: Center(
                            child: Text(
                              _instructionText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Text(
                'Follow the expanding and contracting circle. Syncing your breath helps modulate resting HRV and increase coherence.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
