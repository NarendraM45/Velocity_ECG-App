// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'connection_quality_log.g.dart';

@collection
class ConnectionQualityLog {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late DateTime timestamp;

  double latencyMs = 0;
  double jitterMs = 0;
  double packetLossPercent = 0;
  double throughputPerSecond = 0;
  double qualityScore = 100;
}
