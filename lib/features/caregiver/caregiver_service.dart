// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/auth_provider.dart';
import '../../features/alerts/alert_service.dart';

class CaregiverPeer {
  const CaregiverPeer({
    required this.code,
    required this.token,
  });

  final String code;
  final String token;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'token': token,
      };

  factory CaregiverPeer.fromJson(Map<String, dynamic> json) {
    return CaregiverPeer(
      code: json['code'] as String,
      token: json['token'] as String,
    );
  }
}

class CaregiverService {
  CaregiverService(this.ref);

  final Ref ref;

  Future<String?> getFcmToken() async {
    return FirebaseMessaging.instance.getToken();
  }

  String pairingCodeForToken(String token) {
    final hash = token.hashCode.abs().toRadixString(16).padLeft(8, '0');
    return hash.substring(0, 6).toUpperCase();
  }

  Future<List<CaregiverPeer>> getPeers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('caregiver_peers') ?? <String>[];
    return raw
        .map((entry) => CaregiverPeer.fromJson(jsonDecode(entry) as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePeer(CaregiverPeer peer) async {
    final prefs = await SharedPreferences.getInstance();
    final peers = await getPeers();
    final next = [
      ...peers.where((entry) => entry.code != peer.code),
      peer,
    ];
    await prefs.setStringList(
      'caregiver_peers',
      next.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }

  Future<void> removePeer(String code) async {
    final prefs = await SharedPreferences.getInstance();
    final peers = await getPeers();
    final next = peers.where((entry) => entry.code != code).toList();
    await prefs.setStringList(
      'caregiver_peers',
      next.map((entry) => jsonEncode(entry.toJson())).toList(),
    );
  }

  Future<void> sendAlertRelayRequest(AlertTriggeredEvent event) async {
    final prefs = await SharedPreferences.getInstance();
    final relayUrl = prefs.getString('caregiver_relay_url');
    if (relayUrl == null || relayUrl.isEmpty) return;

    final peers = await getPeers();
    if (peers.isEmpty) return;

    final authState = ref.read(authProvider);
    final payload = jsonEncode(<String, dynamic>{
      'title': 'ECG Alert - ${authState.user?.name ?? 'Patient'}',
      'body': 'HR ${event.bpm} BPM at ${event.timestamp.toLocal()}',
      'data': <String, dynamic>{
        'bpm': event.bpm,
        'classification': event.reason,
      },
      'targets': peers.map((peer) => peer.token).toList(),
    });

    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse(relayUrl));
      request.headers.contentType = ContentType.json;
      request.write(payload);
      await request.close();
    } finally {
      client.close();
    }
  }
}

final caregiverServiceProvider = Provider<CaregiverService>((ref) {
  final service = CaregiverService(ref);
  ref.listen<AsyncValue<AlertTriggeredEvent>>(
    alertEventStreamProvider,
    (_, next) {
      next.whenData(service.sendAlertRelayRequest);
    },
  );
  return service;
});
