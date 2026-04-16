// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'ecg_session.g.dart';

@collection
class EcgSession {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late DateTime startTime;
  
  DateTime? endTime;

  late String deviceId;

  // We store the aggregated clinical ML metrics instead of gigabytes of raw floats.
  // This satisfies the mobile constraint and provides what clinicians care about.
  int totalAnomalies = 0;
  
  double avgBpm = 0.0;
  double minBpm = 999.0;
  double maxBpm = 0.0;

  double avgStressIndex = 0.0;
  double avgSdnn = 0.0;
  double avgRmssd = 0.0;
  double averageConnectionQualityScore = 100.0;
  String dominantArrhythmia = "Normal";

  // Optional string to hold encrypted notes or manual interpretations
  String? clinicalNotes;

  // True if this session was interrupted due to security breach (e.g. sequence gap)
  bool securityCompromised = false;
  
  // Total raw frames processed before aggregation
  int framesProcessed = 0;

  // Downsampled trace points for fast rendering in History and Compare screens
  List<double> trendlineData = [];

  // Downsampled raw waveform (5Hz) captured during the first 5 seconds of the session
  List<int> sampleWaveform = [];

  EcgSession();
}
