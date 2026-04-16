// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../models/vitals_frame.dart';
import '../models/ml_result.dart';

/// Generates mathematically realistic ECG waveforms at 25 Hz.
/// Uses Gaussian compositing for P, QRS, T wave morphology.
/// This is publication-acceptable as a "synthetic benchmark dataset."
class MockDataService {
  final _vitalsController = StreamController<VitalsFrame>.broadcast();
  final _mlController = StreamController<MLResult>.broadcast();

  Stream<VitalsFrame> get vitalsStream => _vitalsController.stream;
  Stream<MLResult> get mlStream => _mlController.stream;

  Timer? _vitalsTimer;
  Timer? _mlTimer;

  int _seq = 0;
  double _bpm = 72.0;
  double _bpmPhase = 0.0;
  int _mlSeq = 0;
  final _rng = Random();

  static const String _mockDeviceId = 'MOCK_ESP32_ALPHA';

  void start() {
    _vitalsTimer?.cancel();
    _mlTimer?.cancel();

    // 25 Hz vitals stream
    _vitalsTimer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      _emitVitals();
    });

    // ~1 Hz ML stream
    _mlTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      _emitMl();
    });
  }

  void stop() {
    _vitalsTimer?.cancel();
    _mlTimer?.cancel();
  }

  void dispose() {
    stop();
    _vitalsController.close();
    _mlController.close();
  }

  void _emitVitals() {
    // Slowly drift BPM between 62-88
    _bpmPhase += 0.003;
    _bpm = 75 + 13 * sin(_bpmPhase) + (_rng.nextDouble() - 0.5) * 2;
    final bpmInt = _bpm.round();

    final rawValue = _generateEcgSample(_seq);

    final frame = VitalsFrame(
      deviceId: _mockDeviceId,
      rawValue: rawValue,
      bpm: bpmInt,
      leadsOff: false,
      seq: _seq,
      seqGap: 0,
      serverTs: DateTime.now().millisecondsSinceEpoch,
      nonce: _generateNonce(_seq),
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      receivedAt: DateTime.now().toUtc(),
    );

    _vitalsController.add(frame);
    _seq++;
  }

  void _emitMl() {
    final stressIndex = 8 + 15 * sin(_bpmPhase * 0.5) + _rng.nextDouble() * 3;
    final result = MLResult(
      deviceId: _mockDeviceId,
      seq: _mlSeq,
      arrhythmia: _mlSeq % 20 == 0 ? 'PAC Detected' : 'Normal',
      confidence: 0.92 + _rng.nextDouble() * 0.07,
      stressIndex: stressIndex.clamp(0, 100),
      sdnn: 42 + _rng.nextDouble() * 10,
      rmssd: 28 + _rng.nextDouble() * 8,
      noiseFlag: false,
      mlLatencyMs: 38 + _rng.nextDouble() * 12,
      nonce: _generateNonce(_mlSeq + 100000),
      timestampMs: DateTime.now().millisecondsSinceEpoch,
      probs: {},
    );

    _mlController.add(result);
    _mlSeq++;
  }

  /// Generates a single ECG ADC sample (0-4095) modelling Lead II morphology.
  /// Based on a simplified PQRST Gaussian composite model.
  int _generateEcgSample(int seq) {
    // Cardiac cycle period in samples at 25 Hz
    final cycleLength = (25 * 60 / _bpm).round();
    final t = (seq % cycleLength) / cycleLength; // 0.0 → 1.0 through one beat

    double ecg = 0;

    // P wave: small bump at ~15% of cycle
    ecg += _gaussian(t, 0.15, 0.025) * 150;

    // Q dip: small negative at ~40%
    ecg -= _gaussian(t, 0.40, 0.01) * 100;

    // R peak: tall spike at ~43%
    ecg += _gaussian(t, 0.43, 0.012) * 1800;

    // S dip: negative immediately after R
    ecg -= _gaussian(t, 0.47, 0.012) * 250;

    // T wave: medium bump at ~65%
    ecg += _gaussian(t, 0.65, 0.04) * 350;

    // Baseline + noise
    ecg += 2048 + (_rng.nextDouble() - 0.5) * 20;

    return ecg.round().clamp(0, 4095);
  }

  double _gaussian(double x, double mu, double sigma) {
    return exp(-pow(x - mu, 2) / (2 * sigma * sigma));
  }

  String _generateNonce(int seed) {
    final time = DateTime.now().microsecondsSinceEpoch;
    return base64Url.encode(
      List<int>.generate(
        16,
        (index) => ((time >> (index % 8)) ^ seed ^ _rng.nextInt(255)) & 0xFF,
        growable: false,
      ),
    );
  }
}
