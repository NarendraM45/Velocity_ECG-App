class DeviceStatus {
  final String deviceId;
  final String status;
  final String? ip;
  final bool? ascon;

  DeviceStatus({
    required this.deviceId,
    required this.status,
    this.ip,
    this.ascon,
  });

  factory DeviceStatus.fromJson(Map<String, dynamic> json) {
    return DeviceStatus(
      deviceId: json['device_id'] as String,
      status: json['status'] as String,
      ip: json['ip'] as String?,
      ascon: json['ascon'] as bool?,
    );
  }
}
