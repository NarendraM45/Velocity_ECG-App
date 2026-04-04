import 'package:isar/isar.dart';

part 'device_binding.g.dart';

@collection
class DeviceBinding {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value, unique: true)
  late String deviceId;

  late String attestationSecretBase64;
  String displayName = '';
  bool isProductionEfuseProvisioned = false;
  DateTime? lastAttestedAt;
}
