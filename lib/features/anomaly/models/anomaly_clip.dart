// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'anomaly_clip.g.dart';

@collection
class AnomalyClip {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime timestamp;

  late String anomalyType; // e.g. "TACHYCARDIA", "BRADYCARDIA", "ARRHYTHMIA"
  
  late int peakBpm;

  // Store exactly 10 seconds of raw telemetry (approx 200-300 points)
  late List<double> ecgData;
}
