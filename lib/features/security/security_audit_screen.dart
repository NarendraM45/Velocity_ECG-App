// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/storage_service.dart';
import '../../models/security_audit_log.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';

class SecurityAuditScreen extends ConsumerWidget {
  const SecurityAuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(securityAuditLogsProvider);
    final filter = ref.watch(securityAuditFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Audit Log'),
        actions: [
          IconButton(
            onPressed: () => _exportLogs(ref),
            icon: const Icon(Icons.file_download_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: filter == null,
                  onTap: () =>
                      ref.read(securityAuditFilterProvider.notifier).state = null,
                ),
                _FilterChip(
                  label: 'Critical',
                  selected: filter == 'critical',
                  onTap: () => ref.read(securityAuditFilterProvider.notifier).state =
                      'critical',
                ),
                _FilterChip(
                  label: 'Warnings',
                  selected: filter == 'warn',
                  onTap: () =>
                      ref.read(securityAuditFilterProvider.notifier).state = 'warn',
                ),
                _FilterChip(
                  label: 'Info',
                  selected: filter == 'info',
                  onTap: () =>
                      ref.read(securityAuditFilterProvider.notifier).state = 'info',
                ),
              ],
            ),
          ),
          Expanded(
            child: logsAsync.when(
              data: (logs) {
                final filtered = filter == null
                    ? logs
                    : logs.where((log) => log.severity.name == filter).toList();
                if (filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      'No audit log entries for this filter.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final log = filtered[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _colorForEvent(log).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(child: _SeverityChip(log: log)),
                              const SizedBox(width: 8),
                              Text(
                                log.timestamp.toLocal().toString().split('.').first,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            log.description,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            log.metadata,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontFamily: 'RobotoMono',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportLogs(WidgetRef ref) async {
    final logs = await ref.read(storageServiceProvider).getSecurityAuditLogs();
    final lines = <String>[
      'timestamp,eventType,severity,description,metadata',
      ...logs.map(
        (log) => '"${log.timestamp.toIso8601String()}","${log.eventType}","${log.severity.name}","${log.description.replaceAll('"', "'")}","${log.metadata.replaceAll('"', "'")}"',
      ),
    ];
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/security_audit_log.csv');
    await file.writeAsString(lines.join('\n'));
    await Share.shareXFiles([XFile(file.path)], subject: 'ECG-SUAS Security Audit Log');
  }

  Color _colorForEvent(SecurityAuditLog log) {
    switch (log.eventType) {
      case 'KEY_ROTATION':
      case 'BIOMETRIC_AUTH':
        return AppTheme.primary;
      case 'TLS_VERIFIED':
      case 'ATTESTATION_PASS':
        return AppTheme.safe;
      case 'TLS_FAILED':
      case 'ATTESTATION_FAIL':
        return AppTheme.alert;
      case 'REPLAY_BLOCKED':
      case 'BIOMETRIC_FAIL':
        return AppTheme.warning;
      default:
        return AppTheme.textSecondary;
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _SeverityChip extends StatelessWidget {
  const _SeverityChip({required this.log});

  final SecurityAuditLog log;

  @override
  Widget build(BuildContext context) {
    final color = switch (log.severity) {
      SecuritySeverity.info => AppTheme.primary,
      SecuritySeverity.warn => AppTheme.warning,
      SecuritySeverity.critical => AppTheme.alert,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '${log.eventType} • ${log.severity.name.toUpperCase()}',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
