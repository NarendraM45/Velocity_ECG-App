// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/theme/app_theme.dart';
import 'providers/emergency_contact_providers.dart';
import 'services/emergency_contact_service.dart';
import 'models/emergency_contact.dart';

class EmergencyContactScreen extends ConsumerWidget {
  const EmergencyContactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(emergencyContactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        actions: [
          IconButton(
            tooltip: 'Add contact',
            icon: const Icon(Icons.add),
            onPressed: () => _showUpsertDialog(context: context, ref: ref),
          )
        ],
      ),
      body: contactsAsync.when(
        data: (contacts) {
          if (contacts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No contacts configured.\nAdd at least one SMS contact for SOS.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            );
          }

          final primary = contacts.where((c) => c.isPrimary).toList(growable: false);
          final ordered = [
            ...primary,
            ...contacts.where((c) => !c.isPrimary),
          ];

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: ordered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _ContactCard(
              contact: ordered[i],
              onEdit: () => _showUpsertDialog(context: context, ref: ref, existing: ordered[i]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Failed to load contacts: $e'),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.black,
        onPressed: () => _showUpsertDialog(context: context, ref: ref),
        icon: const Icon(Icons.person_add),
        label: const Text('ADD'),
      ),
    );
  }

  Future<void> _showUpsertDialog({
    required BuildContext context,
    required WidgetRef ref,
    EmergencyContact? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _EmergencyContactDialog(existing: existing),
    );
  }
}

class _EmergencyContactDialog extends ConsumerStatefulWidget {
  const _EmergencyContactDialog({this.existing});

  final EmergencyContact? existing;

  @override
  ConsumerState<_EmergencyContactDialog> createState() =>
      _EmergencyContactDialogState();
}

class _EmergencyContactDialogState
    extends ConsumerState<_EmergencyContactDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late bool _isPrimary;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _phoneCtrl = TextEditingController(text: widget.existing?.phone ?? '');
    _isPrimary = widget.existing?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? 'Add Emergency Contact'
            : 'Edit Emergency Contact',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone',
              hintText: '+15551234567',
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Primary'),
            subtitle: const Text('Default recipient for SOS SMS'),
            value: _isPrimary,
            activeThumbColor: AppTheme.primary,
            onChanged: (v) => setState(() => _isPrimary = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            FocusManager.instance.primaryFocus?.unfocus();
            final navigator = Navigator.of(context, rootNavigator: true);
            await ref.read(emergencyContactServiceProvider).upsert(
              id: widget.existing?.id,
              name: _nameCtrl.text,
              phone: _phoneCtrl.text,
              isPrimary: _isPrimary,
            );
            navigator.pop();
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ContactCard extends ConsumerWidget {
  final EmergencyContact contact;
  final VoidCallback onEdit;
  const _ContactCard({required this.contact, required this.onEdit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (contact.isPrimary ? AppTheme.primary : AppTheme.textSecondary)
                    .withValues(alpha: 0.12),
              ),
              child: Icon(
                contact.isPrimary ? Icons.star : Icons.person,
                color: contact.isPrimary ? AppTheme.primary : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (contact.isPrimary)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: AppTheme.primary.withValues(alpha: 0.12),
                            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.25)),
                          ),
                          child: const Text(
                            'PRIMARY',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.phone,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit',
              onPressed: onEdit,
              icon: const Icon(Icons.edit, size: 20),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                final svc = ref.read(emergencyContactServiceProvider);
                if (v == 'primary') {
                  await svc.setPrimary(contact.id);
                } else if (v == 'delete') {
                  await svc.delete(contact.id);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'primary', child: Text('Set primary')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

