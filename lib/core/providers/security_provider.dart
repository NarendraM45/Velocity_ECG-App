// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/seq_gap_event.dart';

final seqGapEventProvider = StateProvider<SeqGapEvent?>((ref) => null);
final seqGapCountProvider = StateProvider<int>((ref) => 0);
final latencyMsProvider = StateProvider<int>((ref) => 0);
final boundDeviceIdProvider = StateProvider<String?>((ref) => null);
