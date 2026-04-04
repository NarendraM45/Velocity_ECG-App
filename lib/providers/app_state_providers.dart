import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceBoolNotifier extends StateNotifier<bool> {
  PreferenceBoolNotifier({
    required this.key,
    required this.defaultValue,
  }) : super(defaultValue) {
    _load();
  }

  final String key;
  final bool defaultValue;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(key) ?? defaultValue;
  }

  Future<void> setValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    state = value;
  }
}

final tlsVerifiedProvider = StateProvider<bool>((ref) => false);
final deviceAttestedProvider = StateProvider<bool>((ref) => false);
final replayGuardActiveProvider = StateProvider<bool>((ref) => true);
final blockedPacketsProvider = StateProvider<int>((ref) => 0);
final sessionKeyStartedAtProvider = StateProvider<DateTime?>((ref) => null);
final biometricAuthTimestampProvider = StateProvider<DateTime?>((ref) => null);
final currentSessionIdProvider = StateProvider<String?>((ref) => null);
final offlineBufferActiveProvider = StateProvider<bool>((ref) => false);
final bufferedFramesCountProvider = StateProvider<int>((ref) => 0);
final attestationDevelopmentModeProvider = StateProvider<bool>((ref) => true);
final securityAuditFilterProvider = StateProvider<String?>((ref) => null);
final backgroundedAtProvider = StateProvider<DateTime?>((ref) => null);

final biometricLockEnabledProvider =
    StateNotifierProvider<PreferenceBoolNotifier, bool>((ref) {
  return PreferenceBoolNotifier(
    key: 'biometric_lock_enabled',
    defaultValue: false,
  );
});

final consentGivenPreferenceProvider =
    StateNotifierProvider<PreferenceBoolNotifier, bool>((ref) {
  return PreferenceBoolNotifier(
    key: 'consent_given',
    defaultValue: false,
  );
});

final onboardingCompletePreferenceProvider =
    StateNotifierProvider<PreferenceBoolNotifier, bool>((ref) {
  return PreferenceBoolNotifier(
    key: 'onboarding_complete',
    defaultValue: false,
  );
});

@immutable
class ConnectionQualityState {
  const ConnectionQualityState({
    this.latencyMs = 0,
    this.jitterMs = 0,
    this.packetLossPercent = 0,
    this.throughputPerSecond = 0,
    this.qualityScore = 100,
  });

  final double latencyMs;
  final double jitterMs;
  final double packetLossPercent;
  final double throughputPerSecond;
  final double qualityScore;

  ConnectionQualityState copyWith({
    double? latencyMs,
    double? jitterMs,
    double? packetLossPercent,
    double? throughputPerSecond,
    double? qualityScore,
  }) {
    return ConnectionQualityState(
      latencyMs: latencyMs ?? this.latencyMs,
      jitterMs: jitterMs ?? this.jitterMs,
      packetLossPercent: packetLossPercent ?? this.packetLossPercent,
      throughputPerSecond: throughputPerSecond ?? this.throughputPerSecond,
      qualityScore: qualityScore ?? this.qualityScore,
    );
  }
}

final connectionQualityStateProvider =
    StateProvider<ConnectionQualityState>((ref) => const ConnectionQualityState());
