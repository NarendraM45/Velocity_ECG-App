import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui' as ui;
import 'dart:async';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';

class EcgWaveformController extends ChangeNotifier {
  static const int maxPoints = 125;
  final List<double> buffer = List.filled(maxPoints, 2048.0);
  int writeIndex = 0;

  int _lastRepaintTime = 0;
  double _lastRawValue = 2048.0;

  void addDataPoint(double value) {
    buffer[writeIndex] = value;
    writeIndex = (writeIndex + 1) % maxPoints;

    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = (value - _lastRawValue).abs();

    if (diff > 5 || (now - _lastRepaintTime) > 40) {
      _lastRepaintTime = now;
      _lastRawValue = value;
      notifyListeners();
    }
  }
}

class LiveEcgCard extends ConsumerStatefulWidget {
  const LiveEcgCard({super.key});

  @override
  ConsumerState<LiveEcgCard> createState() => _LiveEcgCardState();
}

class _LiveEcgCardState extends ConsumerState<LiveEcgCard> {
  final EcgWaveformController _controller = EcgWaveformController();
  bool _leadsOff = false;

  ui.Picture? _gridPicture;

  int _lastTs = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _cacheGridPicture(Size size) {
    if (_gridPicture != null) return;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 20) {
      for (double x = 0; x < size.width; x += 4) {
        canvas.drawLine(Offset(x, y), Offset(x + 2, y), paint);
      }
    }
    for (double x = 0; x < size.width; x += 20) {
      for (double y = 0; y < size.height; y += 4) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 2), paint);
      }
    }
    _gridPicture = recorder.endRecording();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(vitalsStreamProvider, (previous, next) {
      next.whenData((frame) {
        _lastTs = frame.timestampMs; // Track silently
        if (_leadsOff != frame.leadsOff) {
          setState(() {
            _leadsOff = frame.leadsOff;
          });
        }
        _controller.addDataPoint(frame.rawValue.toDouble());
      });
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.timeline,
                        color: AppTheme.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'LIVE ECG',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                _LiveStreamBadge(getTimestampMs: () => _lastTs),
              ],
            ),
            if (_leadsOff)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.alert.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'LEADS OFF WARNING - Check Electrodes',
                  style: TextStyle(
                    color: AppTheme.alert,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRect(
                child: RepaintBoundary(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _cacheGridPicture(constraints.biggest);
                      return CustomPaint(
                        size: Size.infinite,
                        painter: EcgPainter(
                          controller: _controller,
                          gridPicture: _gridPicture,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricChip('25 mm/s', Icons.speed),
                _buildMetricChip('10 mm/mV', Icons.straighten),
                _buildMetricChip('60 FPS', Icons.high_quality),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scaleXY(
      begin: 0.98,
      end: 1.0,
      duration: 500.ms,
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildMetricChip(String text, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _LiveStreamBadge extends StatefulWidget {
  final int Function() getTimestampMs;
  const _LiveStreamBadge({required this.getTimestampMs});

  @override
  State<_LiveStreamBadge> createState() => _LiveStreamBadgeState();
}

class _LiveStreamBadgeState extends State<_LiveStreamBadge> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastTs = widget.getTimestampMs();
    
    // If we've never received a packet, assume offline for now
    if (lastTs == 0) {
      return _buildChip('WAITING', Colors.grey);
    }
    
    int diffStr = now - lastTs;
    if (diffStr < 0) diffStr = 0;
    final diffSec = diffStr / 1000;

    if (diffSec < 2) {
      return _buildChip('LIVE', AppTheme.safe);
    } else if (diffSec <= 10) {
      return _buildChip('STALE', Colors.orange);
    } else {
      return _buildChip('OFFLINE', AppTheme.alert);
    }
  }

  Widget _buildChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.6),
                  blurRadius: 4,
                ),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(
            begin: 0.8,
            end: 1.2,
            duration: 600.ms,
          ),
          const SizedBox(width: 6),
          Text(text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class EcgPainter extends CustomPainter {
  final EcgWaveformController controller;
  final ui.Picture? gridPicture;

  EcgPainter({required this.controller, this.gridPicture})
      : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    if (gridPicture != null) {
      canvas.drawPicture(gridPicture!);
    }

    final paint = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final cursorPaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    final path = Path();
    final buffer = controller.buffer;
    final int maxPoints = EcgWaveformController.maxPoints;

    if (size.width == 0 || size.height == 0) return;

    final double xStep = size.width / (maxPoints - 1);

    double getScaledY(double rawY) {
      final normalized = 1.0 - (rawY / 4095.0).clamp(0.0, 1.0);
      return normalized * size.height;
    }

    bool first = true;

    for (int i = 0; i < maxPoints; i++) {
      if (i == controller.writeIndex) {
        first = true;
        continue;
      }

      final x = i * xStep;
      final y = getScaledY(buffer[i]);
      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    final cursorX = controller.writeIndex * xStep;
    canvas.drawLine(
      Offset(cursorX, 0),
      Offset(cursorX, size.height),
      cursorPaint,
    );
  }

  @override
  bool shouldRepaint(covariant EcgPainter oldDelegate) => true;
}
