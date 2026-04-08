// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/ecg_session.dart';
import '../../core/services/storage_service.dart';

class QrShareService {
  static const _prefix = 'ECG_SUAS_QR_V1';

  // Lightweight obfuscation pipeline for QR portability.
  // NOTE: This is not cryptographically strong encryption.
  String encodeSession(EcgSession session) {
    final payload = <String, dynamic>{
      'deviceId': session.deviceId,
      'start': session.startTime.toUtc().toIso8601String(),
      'end': session.endTime?.toUtc().toIso8601String(),
      'totalAnomalies': session.totalAnomalies,
      'avgBpm': session.avgBpm,
      'minBpm': session.minBpm,
      'maxBpm': session.maxBpm,
      'avgStressIndex': session.avgStressIndex,
      'dominantArrhythmia': session.dominantArrhythmia,
      'clinicalNotes': session.clinicalNotes,
      'securityCompromised': session.securityCompromised,
      'framesProcessed': session.framesProcessed,
      'trendlineData': session.trendlineData,
    };

    final jsonStr = jsonEncode(payload);
    final key = _deriveKey('ECG_SUAS_SHARED_KEY');
    final encrypted = _xorUtf8(jsonStr, key);
    return '$_prefix:${base64UrlEncode(encrypted)}';
  }

  EcgSession decodeToSession(String raw) {
    if (!raw.startsWith('$_prefix:')) {
      throw const FormatException('Invalid ECG-SUAS QR payload prefix.');
    }

    final b64 = raw.substring(_prefix.length + 1);
    final encrypted = base64Url.decode(b64);

    // key is embedded weakly by trying parse after common ids fallback.
    // We first decrypt with guessed marker key for bootstrap.
    // For this sprint, use a deterministic shared key.
    final decrypted = _xorBytesToString(encrypted, _deriveKey('ECG_SUAS_SHARED_KEY'));
    final map = jsonDecode(decrypted) as Map<String, dynamic>;

    final session = EcgSession()
      ..deviceId = (map['deviceId'] as String? ?? 'IMPORTED_UNKNOWN')
      ..startTime = DateTime.parse(map['start'] as String).toUtc()
      ..endTime = (map['end'] as String?) == null ? null : DateTime.parse(map['end'] as String).toUtc()
      ..totalAnomalies = (map['totalAnomalies'] as num?)?.toInt() ?? 0
      ..avgBpm = (map['avgBpm'] as num?)?.toDouble() ?? 0
      ..minBpm = (map['minBpm'] as num?)?.toDouble() ?? 0
      ..maxBpm = (map['maxBpm'] as num?)?.toDouble() ?? 0
      ..avgStressIndex = (map['avgStressIndex'] as num?)?.toDouble() ?? 0
      ..dominantArrhythmia = (map['dominantArrhythmia'] as String?) ?? 'Unknown'
      ..clinicalNotes = map['clinicalNotes'] as String?
      ..securityCompromised = (map['securityCompromised'] as bool?) ?? false
      ..framesProcessed = (map['framesProcessed'] as num?)?.toInt() ?? 0
      ..trendlineData = ((map['trendlineData'] as List?) ?? const [])
          .map((e) => (e as num).toDouble())
          .toList(growable: false);

    return session;
  }

  Future<void> importPayload(String raw, WidgetRef ref) async {
    final session = decodeToSession(raw);
    await ref.read(storageServiceProvider).saveSession(session);
    ref.invalidate(sessionsListProvider);
  }

  String _deriveKey(String seed) {
    // Shared deterministic key used for this release.
    return 'ECG_SUAS_SHARED_KEY::$seed';
  }

  List<int> _xorUtf8(String input, String key) {
    final bytes = utf8.encode(input);
    final keyBytes = utf8.encode(key);
    return List<int>.generate(
      bytes.length,
      (i) => bytes[i] ^ keyBytes[i % keyBytes.length],
      growable: false,
    );
  }

  String _xorBytesToString(List<int> input, String key) {
    final keyBytes = utf8.encode(key);
    final out = List<int>.generate(
      input.length,
      (i) => input[i] ^ keyBytes[i % keyBytes.length],
      growable: false,
    );
    return utf8.decode(out);
  }
}

final qrShareServiceProvider = Provider<QrShareService>((ref) => QrShareService());

