import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/emergency_contact.dart';
import '../services/emergency_contact_service.dart';

final emergencyContactsProvider = StreamProvider.autoDispose<List<EmergencyContact>>((ref) {
  final svc = ref.watch(emergencyContactServiceProvider);
  return svc.watchAll();
});

