// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'alert_threshold_model.g.dart';

@collection
class AlertThresholdModel {
  Id id = Isar.autoIncrement;

  int lowerBpm;
  int upperBpm;
  bool vibrationEnabled;
  bool notificationsEnabled;

  AlertThresholdModel({
    this.lowerBpm = 40,
    this.upperBpm = 120,
    this.vibrationEnabled = true,
    this.notificationsEnabled = true,
  });
}
