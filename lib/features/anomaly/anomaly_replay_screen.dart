// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../anomaly/models/anomaly_clip.dart';
import '../../core/models/ecg_session.dart';
import '../../shared/theme/app_theme.dart';
import '../export/fhir_export_service.dart';
import '../monitor/widgets/ecg_painter.dart';

class AnomalyReplayScreen extends ConsumerStatefulWidget {
  final AnomalyClip clip;

  const AnomalyReplayScreen({super.key, required this.clip});

  @override
  ConsumerState<AnomalyReplayScreen> createState() => _AnomalyReplayScreenState();
}

class _AnomalyReplayScreenState extends ConsumerState<AnomalyReplayScreen> {
  int _currentIndex = 0;
  Timer? _timer;
  bool _isPlaying = false;
  late final List<double> _displayBuffer;

  @override
  void initState() {
    super.initState();
    // Initialize empty buffer the size of the clip
    _displayBuffer = List.filled(widget.clip.ecgData.length, 2048.0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay() {
    if (_isPlaying) {
      _timer?.cancel();
      setState(() => _isPlaying = false);
    } else {
      if (_currentIndex >= widget.clip.ecgData.length) {
        _currentIndex = 0;
        _displayBuffer.fillRange(0, _displayBuffer.length, 2048.0);
      }
      
      setState(() => _isPlaying = true);
      _timer = Timer.periodic(const Duration(milliseconds: 33), (timer) {
        if (_currentIndex >= widget.clip.ecgData.length) {
          timer.cancel();
          setState(() => _isPlaying = false);
          return;
        }

        setState(() {
          // Play 3 samples per tick (~100Hz approximate replay speed)
          for (int i = 0; i < 3 && _currentIndex < widget.clip.ecgData.length; i++) {
            _displayBuffer[_currentIndex] = widget.clip.ecgData[_currentIndex];
            _currentIndex++;
          }
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anomaly Replay'),
        backgroundColor: AppTheme.alert.withValues(alpha: 0.1),
        actions: [
          IconButton(
            icon: const Icon(Icons.data_object),
            tooltip: 'Export FHIR R4',
            onPressed: () {
              final pseudoSession = EcgSession()
                ..deviceId = 'ANOMALY_${widget.clip.id}'
                ..startTime = widget.clip.timestamp
                ..endTime = widget.clip.timestamp
                ..avgBpm = widget.clip.peakBpm.toDouble()
                ..dominantArrhythmia = widget.clip.anomalyType
                ..avgSdnn = 0
                ..avgRmssd = 0;
              ref.read(fhirExportServiceProvider).shareObservation(pseudoSession);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF080C18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.clip.anomalyType,
                      style: const TextStyle(color: AppTheme.alert, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Peak BPM: ${widget.clip.peakBpm}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
                Text(
                  widget.clip.timestamp.toString().substring(0, 19),
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: CustomPaint(
              painter: EcgPainter(
                data: _displayBuffer,
                currentIndex: _currentIndex,
                sweepWidth: 5,
                colorOverride: AppTheme.alert,
                gridColorOverride: AppTheme.primary.withValues(alpha: 0.1),
              ),
              child: Container(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32.0),
            child: FloatingActionButton.large(
              onPressed: _togglePlay,
              backgroundColor: _isPlaying ? AppTheme.warning : AppTheme.alert,
              child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 40),
            ),
          ),
        ],
      ),
    );
  }
}
