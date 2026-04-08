// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import 'exceptions.dart';

// Replace assets/certs/broker_ca.crt whenever the live broker CA certificate rotates.
class BrokerTlsConfigurator {
  static const String assetPath = 'assets/certs/broker_ca.crt';

  Future<void> configure(MqttServerClient client) async {
    final certBytes = await _loadCertificateBytes();
    final context = SecurityContext(withTrustedRoots: false);
    context.setTrustedCertificatesBytes(certBytes);

    client.secure = true;
    client.securityContext = context;
    client.onBadCertificate = (certificate) => false;
  }

  Future<Uint8List> _loadCertificateBytes() async {
    try {
      final data = await rootBundle.load(assetPath);
      return data.buffer.asUint8List();
    } on FlutterError catch (error) {
      throw CertificateValidationException(
        'Broker CA certificate missing at $assetPath: $error',
      );
    } catch (error) {
      throw CertificateValidationException(
        'Broker CA certificate could not be parsed: $error',
      );
    }
  }
}
