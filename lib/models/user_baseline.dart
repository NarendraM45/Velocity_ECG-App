// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'user_baseline.g.dart';

@collection
class UserBaseline {
  Id id = Isar.autoIncrement;

  double restingHR = 0;
  double sdnnBaseline = 0;
  double rmssdBaseline = 0;
  late DateTime calibrationStartDate;
  late DateTime calibrationEndDate;
  bool isCalibrated = false;
  int sessionCount = 0;
}
