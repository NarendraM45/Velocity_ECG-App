import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/settings_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/mqtt_service.dart';
import '../../core/services/storage_service.dart';
import '../../features/analytics/baseline_calibration_service.dart';
import '../alerts/emergency_sos_controller.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/hud_toast.dart';
import '../auth/biometric_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final useMock = ref.watch(useMockDataProvider);
    final brokerIp = ref.watch(mqttBrokerIpProvider);
    final mqttState = ref.watch(mqttServiceProvider);
    final authState = ref.watch(authProvider);
    final debugSos = ref.watch(sosDebugSimulationProvider);
    final biometricLock = ref.watch(biometricLockEnabledProvider);
    final bufferedFrames = ref.watch(bufferedFramesCountProvider);

    final isDark = themeMode == ThemeMode.dark;
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // ── User Profile ───────────────────────────────────────────────────
          const _Section(title: 'USER PROFILE', delay: 0),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primary.withValues(alpha: 0.3),
                          AppTheme.secondary.withValues(alpha: 0.2),
                        ],
                      ),
                    ),
                    child: const Icon(Icons.person, color: AppTheme.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name.isNotEmpty == true ? user!.name : 'Guest User',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.phone ?? 'Not logged in',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppTheme.alert),
                    tooltip: 'Logout',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Logout?'),
                          content: const Text('Are you sure you want to log out? Local data will be preserved.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                ref.read(authProvider.notifier).logout();
                                Navigator.pop(ctx);
                              },
                              child: const Text('Logout', style: TextStyle(color: AppTheme.alert)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),

          const SizedBox(height: 20),

          // ── Appearance ─────────────────────────────────────────────────────
          const _Section(title: 'APPEARANCE', delay: 100),
          Card(
            child: Column(
              children: [
                _AnimatedToggleTile(
                  icon: isDark ? Icons.dark_mode : Icons.light_mode,
                  iconColor: isDark ? AppTheme.primary : const Color(0xFFFFB800),
                  title: 'Dark Mode',
                  subtitle: isDark ? 'Scientific dark display' : 'Clinical light display',
                  value: isDark,
                  onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                  delay: 150,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.05),

          const SizedBox(height: 20),

          // ── Data Source ────────────────────────────────────────────────────
          const _Section(title: 'DATA SOURCE', delay: 200),
          Card(
            child: Column(
              children: [
                _AnimatedToggleTile(
                  icon: useMock ? Icons.science : Icons.router,
                  iconColor: useMock ? AppTheme.safe : AppTheme.primary,
                  title: 'Mock Data Mode',
                  subtitle: useMock
                      ? 'Synthetic 25Hz PQRST waveform (no MQTT needed)'
                      : 'Live MQTT stream from ESP32/Linux broker',
                  value: useMock,
                  onChanged: (_) => ref.read(useMockDataProvider.notifier).toggle(),
                  delay: 250,
                ),
                const Divider(height: 1, indent: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: useMock
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('MQTT Broker IP',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 1)),
                              const SizedBox(height: 8),
                              _BrokerIpField(
                                initialValue: brokerIp,
                                onScan: () => context.push('/settings/device-discovery'),
                                onSave: (ip) async {
                                  await ref.read(mqttBrokerIpProvider.notifier).update(ip);
                                  if (!context.mounted) return;
                                  ref.read(mqttServiceProvider.notifier).reconnect();
                                  HudToast.show(
                                    context,
                                    message: 'Broker IP updated. Reconnecting...',
                                    type: HudToastType.info,
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    width: 8, height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: mqttState.valueOrNull == MqttConnectionState.connected
                                          ? AppTheme.safe
                                          : AppTheme.warning,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    mqttState.valueOrNull?.name.toUpperCase() ?? 'UNKNOWN',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mqttState.valueOrNull == MqttConnectionState.connected
                                          ? AppTheme.safe
                                          : AppTheme.warning,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),

          const SizedBox(height: 20),

          // ── Alerts ───────────────────────────────────────────────────────────
          const _Section(title: 'ALERTS & THRESHOLDS', delay: 280),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.crisis_alert, color: AppTheme.alert),
                  title: const Text('Configure Smart Alerts'),
                  subtitle: const Text('Adjust BPM thresholds & haptics'),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    context.push('/settings/thresholds');
                  },
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  leading: const Icon(Icons.contact_phone, color: AppTheme.primary),
                  title: const Text('Emergency Contacts'),
                  subtitle: const Text('SOS SMS recipient list'),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () {
                    context.push('/settings/emergency-contacts');
                  },
                ),
                const Divider(height: 1, indent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.bug_report, color: AppTheme.warning),
                  title: const Text('Debug SOS Simulation'),
                  subtitle: const Text('Instantly simulate BPM > 180 emergency overlay'),
                  value: debugSos,
                  onChanged: (enabled) {
                    ref.read(sosDebugSimulationProvider.notifier).state = enabled;
                    if (enabled) {
                      ref.read(emergencySosControllerProvider.notifier).trigger(
                            EmergencySosEvent(
                              deviceId: 'DEBUG_SIM',
                              bpm: 181,
                              triggeredAt: DateTime.now().toUtc(),
                            ),
                          );
                    } else {
                      ref.read(emergencySosControllerProvider.notifier).clear();
                    }
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 280.ms).slideX(begin: -0.05),

          const SizedBox(height: 20),

          // ── Security ───────────────────────────────────────────────────────
          const _Section(title: 'SECURITY', delay: 300),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _InfoRow('Encryption', 'ASCON-128 + AES-256-GCM'),
                  const _InfoRow('Transport', 'TLS 1.3 MQTT'),
                  const _InfoRow('Key Storage', 'ESP32 eFuse Hardware Root'),
                  const _InfoRow('Local Storage', 'Isar NoSQL (on-device)'),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.fingerprint, color: AppTheme.primary),
                    title: const Text('Biometric Lock'),
                    subtitle: const Text('Require biometrics on open, resume, and sensitive actions'),
                    value: biometricLock,
                    onChanged: (enabled) async {
                      if (!enabled) {
                        final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Disable biometric lock?'),
                                content: const Text(
                                  'Disabling biometric lock reduces data security. Are you sure?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text(
                                      'Disable',
                                      style: TextStyle(color: AppTheme.alert),
                                    ),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                        if (!confirmed) return;
                      } else {
                        try {
                          final result = await ref.read(biometricServiceProvider).authenticate(
                            reason: 'Authenticate to enable App Lock',
                          );
                          if (result != BiometricResult.success) {
                            if (!context.mounted) return;
                            HudToast.show(
                              context,
                              message: 'Authentication failed. Please check your device settings.',
                              type: HudToastType.error,
                            );
                            return;
                          }
                        } catch (e) {
                          if (!context.mounted) return;
                          HudToast.show(
                            context,
                            message: 'Biometric hardware unavailable.',
                            type: HudToastType.error,
                          );
                          return;
                        }
                      }
                      await ref.read(biometricLockEnabledProvider.notifier).setValue(enabled);
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.link_off, color: AppTheme.alert),
                    label: const Text('Reset Device Binding', style: TextStyle(color: AppTheme.alert)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.alert),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      await ref.read(mqttServiceProvider.notifier).resetBinding();
                      if (!context.mounted) return;
                      HudToast.show(
                        context,
                        message: 'Device binding cleared.',
                        type: HudToastType.warning,
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.tune, color: AppTheme.primary),
                    label: const Text('Recalibrate Baseline'),
                    onPressed: () async {
                      await ref.read(baselineCalibrationServiceProvider).resetBaseline();
                      if (!context.mounted) return;
                      HudToast.show(
                        context,
                        message: 'Baseline calibration reset.',
                        type: HudToastType.info,
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.admin_panel_settings_outlined, color: AppTheme.primary),
                    title: const Text('Security Audit Log'),
                    subtitle: const Text('View TLS, replay, attestation, and biometric events'),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => context.push('/settings/security-audit'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.groups_outlined, color: AppTheme.primary),
                    title: const Text('Caregiver Network'),
                    subtitle: const Text('Pair caregiver devices for alert forwarding'),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => context.push('/settings/caregiver-network'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.primary),
                    title: const Text('View Consent & Privacy Policy'),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => context.push('/settings/consent'),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow('Buffered Frames', '$bufferedFrames'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.delete_forever_outlined, color: AppTheme.alert),
                    label: const Text(
                      'Withdraw Consent',
                      style: TextStyle(color: AppTheme.alert),
                    ),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Withdraw consent?'),
                              content: const Text(
                                'This clears all local ECG-SUAS data and returns to the consent screen.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    'Withdraw',
                                    style: TextStyle(color: AppTheme.alert),
                                  ),
                                ),
                              ],
                            ),
                          ) ??
                          false;
                      if (!confirmed) return;
                      if (!context.mounted) return;
                      final router = GoRouter.of(context);
                      await ref.read(storageServiceProvider).clearAll();
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.clear();
                      router.go('/consent');
                    },
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.05),

          const SizedBox(height: 20),

          // ── About ──────────────────────────────────────────────────────────
          const _Section(title: 'ABOUT', delay: 400),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: const [
                  _InfoRow('Version', '1.0.0+1'),
                  _InfoRow('Protocol', 'MQTT QoS 0/1'),
                  _InfoRow('Render', '60fps CustomPainter'),
                  _InfoRow('Architecture', 'Riverpod + Isar + GoRouter'),
                  _InfoRow('Auth', 'Firebase Phone Auth'),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.05),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ── Helper Widgets ────────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  final String title;
  final int delay;
  const _Section({required this.title, required this.delay});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: -0.1);
  }
}

class _AnimatedToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final int delay;

  const _AnimatedToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: Icon(icon, key: ValueKey(icon), color: iconColor, size: 28),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      value: value,
      onChanged: onChanged,
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideX(begin: -0.05);
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

class _BrokerIpField extends StatefulWidget {
  final String initialValue;
  final VoidCallback onScan;
  final ValueChanged<String> onSave;
  const _BrokerIpField({
    required this.initialValue,
    required this.onScan,
    required this.onSave,
  });

  @override
  State<_BrokerIpField> createState() => _BrokerIpFieldState();
}

class _BrokerIpFieldState extends State<_BrokerIpField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.primary, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: widget.onScan,
          icon: const Icon(Icons.radar, color: AppTheme.primary),
          tooltip: 'Find device',
        ),
        const SizedBox(width: 4),
        ElevatedButton(
          onPressed: () => widget.onSave(_ctrl.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
