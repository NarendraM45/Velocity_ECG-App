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
