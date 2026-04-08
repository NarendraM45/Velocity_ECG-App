// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
class SeqGapEvent {
  final String deviceId;
  final int expectedSeq;
  final int receivedSeq;
  final String reason;
  final DateTime timestamp;

  SeqGapEvent({
    required this.deviceId,
    required this.expectedSeq,
    required this.receivedSeq,
    required this.reason,
    required this.timestamp,
  });
}
