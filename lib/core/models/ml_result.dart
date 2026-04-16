// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
class MLResult {
  final String deviceId;
  final int seq;               
  final String arrhythmia;     
  final double confidence;        
  final double stressIndex;       
  final double sdnn;              
  final double rmssd;             
  final bool noiseFlag;
  final double mlLatencyMs;
  final String nonce;
  final int timestampMs;
  final Map<String, double> probs;

  MLResult({
    required this.deviceId,
    required this.seq,
    required this.arrhythmia,
    required this.confidence,
    required this.stressIndex,
    required this.sdnn,
    required this.rmssd,
    required this.noiseFlag,
    required this.mlLatencyMs,
    required this.nonce,
    required this.timestampMs,
    required this.probs,
  });

  factory MLResult.fromJson(Map<String, dynamic> json) {
    return MLResult(
      deviceId: json['device_id'] as String,
      seq: (json['seq'] as num).toInt(),
      arrhythmia: json['arrhythmia'] ?? "Unknown",
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      stressIndex: (json['stress_index'] as num?)?.toDouble() ?? 0.0,
      sdnn: (json['sdnn'] as num?)?.toDouble() ?? 0.0,
      rmssd: (json['rmssd'] as num?)?.toDouble() ?? 0.0,
      noiseFlag: (json['noise_flag'] as bool?) ?? false,
      mlLatencyMs: (json['ml_latency_ms'] as num?)?.toDouble() ?? 0.0,
      nonce: json['nonce'] as String? ?? '',
      timestampMs: (json['timestamp_ms'] as num?)?.toInt() ?? 0,
      probs: (json['probs'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toDouble()),
          ) ?? {},
    );
  }
}
