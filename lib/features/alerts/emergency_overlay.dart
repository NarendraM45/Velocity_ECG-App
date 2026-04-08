// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/theme/app_theme.dart';
import 'emergency_sos_controller.dart';
import 'providers/emergency_contact_providers.dart';

class EmergencySosOverlay extends ConsumerWidget {
  final EmergencySosEvent event;
  final VoidCallback onDismiss;

  const EmergencySosOverlay({
    super.key,
    required this.event,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(emergencyContactsProvider);

    return Material(
      color: Colors.black.withValues(alpha: 0.88),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.alert.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.alert.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.sos_rounded, color: AppTheme.alert),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'EMERGENCY SOS',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onDismiss,
                    child: const Text('DISMISS', style: TextStyle(color: AppTheme.textSecondary)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _StatLine(label: 'Device', value: event.deviceId),
              _StatLine(label: 'BPM', value: event.bpm.toString(), valueColor: AppTheme.alert),
              _StatLine(label: 'Triggered', value: event.triggeredAt.toLocal().toString()),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0xFF0B1022),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.18)),
                ),
                child: const Text(
                  'Select a contact to compose an SOS SMS with device + vitals context.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.35),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: contactsAsync.when(
                  data: (contacts) {
                    if (contacts.isEmpty) {
                      return const Center(
                        child: Text(
                          'No emergency contacts configured.\nAdd one in Settings → Emergency Contacts.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      );
                    }

                    final primary = contacts.where((c) => c.isPrimary).toList(growable: false);
                    final ordered = [
                      ...primary,
                      ...contacts.where((c) => !c.isPrimary),
                    ];

                    return ListView.separated(
                      itemCount: ordered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final c = ordered[i];
                        return ListTile(
                          tileColor: Colors.white.withValues(alpha: 0.04),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.10)),
                          ),
                          leading: Icon(
                            c.isPrimary ? Icons.star : Icons.sms,
                            color: c.isPrimary ? AppTheme.primary : AppTheme.textSecondary,
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            c.phone,
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                          trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                          onTap: () => _composeSms(c.phone),
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  ),
                  error: (e, _) => Center(
                    child: Text('Failed to load contacts: $e', style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _composeSms(String phone) async {
    final message = Uri.encodeComponent(
      'ECG-SUAS SOS\n'
      'Device: ${event.deviceId}\n'
      'BPM: ${event.bpm}\n'
      'Triggered: ${event.triggeredAt.toUtc().toIso8601String()}\n'
      'Action: Please check immediately.',
    );

    final uri = Uri.parse('sms:$phone?body=$message');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _StatLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatLine({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

