// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
class VitalsFrame {
  final String deviceId;
  final int rawValue;      
  final int bpm;
  final bool leadsOff;
  final int seq;
  final int seqGap;        
  final int serverTs;      
  final String nonce;
  final int timestampMs;
  final DateTime receivedAt; 

  VitalsFrame({
    required this.deviceId,
    required this.rawValue,
    required this.bpm,
    required this.leadsOff,
    required this.seq,
    required this.seqGap,
    required this.serverTs,
    required this.nonce,
    required this.timestampMs,
    required this.receivedAt,
  });

  Duration get totalLatency =>
    receivedAt.difference(DateTime.fromMillisecondsSinceEpoch(serverTs, isUtc: true));

  factory VitalsFrame.fromJson(Map<String, dynamic> json) {
    return VitalsFrame(
      deviceId: json['device_id'] as String,
      rawValue: (json['raw_value'] as num).toInt(),
      bpm: (json['bpm'] as num).toInt(),
      leadsOff: json['leads_off'] as bool,
      seq: (json['seq'] as num).toInt(),
      seqGap: (json['seq_gap'] as num).toInt(),
      serverTs: (json['server_ts'] as num).toInt(),
      nonce: json['nonce'] as String? ?? '',
      timestampMs: (json['timestamp_ms'] as num?)?.toInt() ?? 0,
      receivedAt: DateTime.now().toUtc(),
    );
  }
}
