import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/models/ml_result.dart';
import '../../core/services/mqtt_service.dart';
import '../../shared/theme/app_theme.dart';

class BreathingGuideScreen extends ConsumerStatefulWidget {
  const BreathingGuideScreen({super.key});

  @override
  ConsumerState<BreathingGuideScreen> createState() => _BreathingGuideScreenState();
}

enum BreathPhase { inhale, holdOut, exhale, holdIn }

class _BreathingGuideScreenState extends ConsumerState<BreathingGuideScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  
  BreathPhase _phase = BreathPhase.inhale;
  String _instructionText = "Inhale...";
  
  double _coherenceScore = 0.0;
  final List<double> _rmssdBuffer = [];
  ProviderSubscription<AsyncValue<MLResult>>? _mlSub;

  @override
  void initState() {
    super.initState();
    
    // Total cycle: 4s inhale, 1s hold, 6s exhale, 1s hold = 12s
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    _controller.addListener(_updatePhase);
    _controller.repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mlSub = ref.listenManual<AsyncValue<MLResult>>(mlStreamProvider, (_, next) {
        next.whenData((result) {
        if (!mounted) return;
        
        setState(() {
          _rmssdBuffer.add(result.rmssd);
          if (_rmssdBuffer.length > 10) _rmssdBuffer.removeAt(0);

          // Calculate a simple coherence score based on average RMSSD
          if (_rmssdBuffer.isNotEmpty) {
            final avgRmssd = _rmssdBuffer.reduce((a, b) => a + b) / _rmssdBuffer.length;
            // Map RMSSD (roughly 10 - 60) to a 0-100 Coherence scale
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

    if (t < 4/12) { // 0 to 4s
      nextPhase = BreathPhase.inhale;
      nextText = "Inhale Deeply";
    } else if (t < 5/12) { // 4s to 5s
      nextPhase = BreathPhase.holdIn;
      nextText = "Hold";
    } else if (t < 11/12) { // 5s to 11s
      nextPhase = BreathPhase.exhale;
      nextText = "Exhale Slowly";
    } else { // 11s to 12s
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

  // Helper method to map animation value to circle scale
  double get _currentScale {
    final t = _controller.value;
    // 0 -> 4/12: Inhale (scale 1 to 2)
    if (t < 4/12) return 1.0 + (t / (4/12));
    // 4/12 -> 5/12: Hold in (scale 2)
    if (t < 5/12) return 2.0;
    // 5/12 -> 11/12: Exhale (scale 2 to 1)
    if (t < 11/12) return 2.0 - ((t - 5/12) / (6/12));
    // 11/12 -> 12/12: Hold out (scale 1)
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    Color phaseColor = _phase == BreathPhase.inhale || _phase == BreathPhase.holdIn 
        ? AppTheme.primary 
        : const Color(0xFF00D4FF);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coherence Training'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            
            // Coherence Score Display
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Coherence Score', style: TextStyle(color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        _coherenceScore.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 28, 
                          fontWeight: FontWeight.bold,
                          color: _coherenceScore > 60 ? AppTheme.safe : AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.psychology, 
                    size: 40, 
                    color: _coherenceScore > 60 ? AppTheme.safe : AppTheme.primary,
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),

            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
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
                      transform: Matrix4.diagonal3Values(_currentScale, _currentScale, 1),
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
                ),
              ),
            ),

            // Help text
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
