// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/services/storage_service.dart';
import '../models/emergency_contact.dart';

class EmergencyContactService {
  final Isar _isar;

  EmergencyContactService(this._isar);

  Stream<List<EmergencyContact>> watchAll() {
    return _isar.emergencyContacts.where().sortByCreatedAtDesc().watch(fireImmediately: true);
  }

  Future<List<EmergencyContact>> getAll() {
    return _isar.emergencyContacts.where().sortByCreatedAtDesc().findAll();
  }

  Future<void> upsert({
    Id? id,
    required String name,
    required String phone,
    bool? isPrimary,
  }) async {
    final n = name.trim();
    final p = phone.trim();
    if (n.isEmpty || p.isEmpty) return;

    await _isar.writeTxn(() async {
      EmergencyContact c;
      if (id != null) {
        c = await _isar.emergencyContacts.get(id) ?? EmergencyContact();
        c.id = id;
      } else {
        c = EmergencyContact()..createdAt = DateTime.now().toUtc();
      }

      c.name = n;
      c.phone = p;
      if (isPrimary != null) c.isPrimary = isPrimary;

      if (c.isPrimary) {
        final all = await _isar.emergencyContacts.where().findAll();
        for (final other in all) {
          if (other.id != c.id && other.isPrimary) {
            other.isPrimary = false;
            await _isar.emergencyContacts.put(other);
          }
        }
      }

      await _isar.emergencyContacts.put(c);
    });
  }

  Future<void> delete(Id id) async {
    await _isar.writeTxn(() async {
      await _isar.emergencyContacts.delete(id);
    });
  }

  Future<void> setPrimary(Id id) async {
    await _isar.writeTxn(() async {
      final all = await _isar.emergencyContacts.where().findAll();
      for (final c in all) {
        final shouldBe = c.id == id;
        if (c.isPrimary != shouldBe) {
          c.isPrimary = shouldBe;
          await _isar.emergencyContacts.put(c);
        }
      }
    });
  }
}

final emergencyContactServiceProvider = Provider<EmergencyContactService>((ref) {
  final isar = ref.watch(isarProvider);
  return EmergencyContactService(isar);
});

