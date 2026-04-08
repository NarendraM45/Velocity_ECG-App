// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'ecg_annotation.g.dart';

@collection
class EcgAnnotation {
  Id id = Isar.autoIncrement;

  // The timestamp associated with the annotated ECG reading
  @Index(type: IndexType.value)
  late DateTime timestamp;

  // X coordinate relative to the 300 sample buffer that was annotated (useful for immediate re-rendering)
  late int bufferIndex;

  // Annotated note string
  late String note;

  // Optionally link back to an EcgSession or a patient/device
  late String deviceId;
}
