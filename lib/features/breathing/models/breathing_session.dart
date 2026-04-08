// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'breathing_session.g.dart';

@collection
class BreathingSession {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late DateTime timestamp;

  late int durationSeconds;
  
  late double startingCoherence;
  late double endingCoherence;
  late double averageCoherence;

  // We can track the array of coherence scores during the session to draw a sparkline later if desired
  List<double> coherenceTrend = [];
}
