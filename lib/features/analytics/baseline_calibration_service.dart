// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/storage_service.dart';
import '../../models/user_baseline.dart';

class BaselineReadyEvent {
  BaselineReadyEvent(this.baseline);

  final UserBaseline baseline;
}

class BaselineCalibrationService {
  BaselineCalibrationService(this.ref);

  final Ref ref;

  Future<UserBaseline?> calibrateIfReady() async {
    final sessions = await ref.read(storageServiceProvider).getAllSessions();
    if (sessions.length < 7) {
      return null;
    }

    final sample = sessions.take(7).toList();
    final resting = _median(sample.map((session) => session.avgBpm).toList());
    final sdnn = _median(sample.map((session) => session.avgSdnn).toList());
    final rmssd = _median(sample.map((session) => session.avgRmssd).toList());

    final baseline = UserBaseline()
      ..restingHR = resting
      ..sdnnBaseline = sdnn
      ..rmssdBaseline = rmssd
      ..calibrationStartDate = sample.last.startTime
      ..calibrationEndDate = sample.first.startTime
      ..isCalibrated = true
      ..sessionCount = sample.length;

    await ref.read(storageServiceProvider).saveUserBaseline(baseline);
    return baseline;
  }

  Future<void> resetBaseline() {
    return ref.read(storageServiceProvider).clearUserBaseline();
  }

  double _median(List<double> values) {
    final sorted = [...values]..sort();
    if (sorted.isEmpty) return 0;
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      return sorted[middle];
    }
    return (sorted[middle - 1] + sorted[middle]) / 2;
  }
}

final baselineCalibrationServiceProvider =
    Provider<BaselineCalibrationService>((ref) {
  return BaselineCalibrationService(ref);
});
