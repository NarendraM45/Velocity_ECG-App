// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multicast_dns/multicast_dns.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DiscoveredDevice {
  const DiscoveredDevice({
    required this.deviceName,
    required this.ipAddress,
    required this.port,
    required this.rssi,
  });

  final String deviceName;
  final String ipAddress;
  final int port;
  final int rssi;
}

class DeviceDiscoveryService {
  Future<List<DiscoveredDevice>> discover() async {
    final client = MDnsClient();
    await client.start();
    final results = <DiscoveredDevice>[];
    try {
      await for (final ptr
          in client.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer('_mqtt._tcp.local'),
      ).timeout(const Duration(seconds: 5))) {
        await for (final srv
            in client.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(ptr.domainName),
        )) {
          await for (final ip
              in client.lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv4(srv.target),
          )) {
            results.add(
              DiscoveredDevice(
                deviceName: ptr.domainName,
                ipAddress: ip.address.address,
                port: srv.port,
                rssi: 0,
              ),
            );
          }
        }
      }
    } on TimeoutException {
      return results;
    } finally {
      client.stop();
    }
    return results;
  }

  Future<void> selectDevice(DiscoveredDevice device) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mqtt_broker_ip', device.ipAddress);
    await prefs.setInt('mqtt_broker_port', device.port);
  }
}

final deviceDiscoveryServiceProvider = Provider<DeviceDiscoveryService>((ref) {
  return DeviceDiscoveryService();
});
