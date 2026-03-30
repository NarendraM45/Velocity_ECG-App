class VitalsFrame {
  final String deviceId;
  final int rawValue;      
  final int bpm;
  final bool leadsOff;
  final int seq;
  final int seqGap;        
  final int serverTs;      
  final DateTime receivedAt; 

  VitalsFrame({
    required this.deviceId,
    required this.rawValue,
    required this.bpm,
    required this.leadsOff,
    required this.seq,
    required this.seqGap,
    required this.serverTs,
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
      receivedAt: DateTime.now().toUtc(),
    );
  }
}
