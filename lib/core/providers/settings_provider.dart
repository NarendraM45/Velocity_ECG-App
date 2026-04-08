// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

// ── Theme Mode ────────────────────────────────────────────────────────────────
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? true;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await prefs.setBool('is_dark_mode', newMode == ThemeMode.dark);
    state = newMode;
  }
}

final isDarkModeProvider = NotifierProvider<IsDarkModeNotifier, bool>(() {
  return IsDarkModeNotifier();
});

class IsDarkModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(themeModeProvider) == ThemeMode.dark;
  }

  Future<void> toggle() async {
    await ref.read(themeModeProvider.notifier).toggle();
  }
}

// ── Mock Data Toggle ──────────────────────────────────────────────────────────
final useMockDataProvider = StateNotifierProvider<MockDataNotifier, bool>((ref) {
  return MockDataNotifier();
});

class MockDataNotifier extends StateNotifier<bool> {
  MockDataNotifier() : super(true) { // Default ON so app works without MQTT
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('use_mock_data') ?? true;
  }

  Future<void> toggle() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('use_mock_data', !state);
    state = !state;
  }
}

// ── MQTT Broker IP ────────────────────────────────────────────────────────────
final mqttBrokerIpProvider = StateNotifierProvider<MqttBrokerNotifier, String>((ref) {
  return MqttBrokerNotifier();
});

class MqttBrokerNotifier extends StateNotifier<String> {
  MqttBrokerNotifier() : super('10.0.2.15') {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString('mqtt_broker_ip') ?? '10.0.2.15';
  }

  Future<void> update(String ip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mqtt_broker_ip', ip);
    state = ip;
  }
}

final mqttBrokerPortProvider = StateNotifierProvider<MqttBrokerPortNotifier, int>((ref) {
  return MqttBrokerPortNotifier();
});

class MqttBrokerPortNotifier extends StateNotifier<int> {
  MqttBrokerPortNotifier() : super(8883) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt('mqtt_broker_port') ?? 8883;
  }

  Future<void> update(int port) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mqtt_broker_port', port);
    state = port;
  }
}
