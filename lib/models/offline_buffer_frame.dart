// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'offline_buffer_frame.g.dart';

@collection
class OfflineBufferFrame {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String sessionId;

  @Index(type: IndexType.value)
  late int timestampMs;

  late List<double> rawPoints;
  late int bpm;
  bool synced = false;
}
