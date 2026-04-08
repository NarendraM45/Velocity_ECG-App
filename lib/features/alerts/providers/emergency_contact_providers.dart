// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/emergency_contact.dart';
import '../services/emergency_contact_service.dart';

final emergencyContactsProvider = StreamProvider<List<EmergencyContact>>((ref) {
  final svc = ref.watch(emergencyContactServiceProvider);
  return svc.watchAll();
});

