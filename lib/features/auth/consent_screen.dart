// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/providers/auth_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/storage_service.dart';
import '../../models/consent_record.dart';
import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key, this.readOnly = false});

  final bool readOnly;

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolledToBottom = false;
  bool _researchSharingAgreed = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrolledToBottom &&
          _scrollController.position.maxScrollExtent > 0 &&
          _scrollController.offset >=
              _scrollController.position.maxScrollExtent - 24) {
        setState(() => _scrolledToBottom = true);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent <= 0) {
        setState(() => _scrolledToBottom = true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _agree() async {
    final authState = ref.read(authProvider);
    final record = ConsentRecord()
      ..consentGivenAt = DateTime.now().toUtc()
      ..consentVersion = '1.0'
      ..userPhone = authState.user?.phone ?? authState.pendingPhone ?? 'unknown'
      ..dataUsageAgreed = true
      ..researchSharingAgreed = _researchSharingAgreed;

    await ref.read(storageServiceProvider).saveConsentRecord(record);
    await ref.read(consentGivenPreferenceProvider.notifier).setValue(true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('consent_given', true);
    if (!mounted) return;
    context.go('/onboarding');
  }

  Future<void> _decline() async {
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.readOnly
        ? 'Consent & Privacy Policy'
        : 'Informed Consent';
    final isDark = ref.watch(isDarkModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            color: Colors.cyan,
            onPressed: () => ref.read(isDarkModeProvider.notifier).toggle(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _section(
                        title: 'What data we collect',
                        bullets: const [
                          'ECG waveforms',
                          'HRV metrics',
                          'Device ID',
                          'Session timestamps',
                          'No location, no contacts, no camera access',
                        ],
                      ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
                      const SizedBox(height: 20),
                      _section(
                        title: 'How it is stored',
                        bullets: const [
                          'Data is stored locally on-device in Isar.',
                          'No raw ECG is uploaded to a remote cloud service.',
                          'MQTT traffic is routed only to your configured local broker.',
                        ],
                      ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.05),
                      const SizedBox(height: 20),
                      const Text(
                        'Research sharing (optional)',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'RobotoMono',
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.05),
                      const SizedBox(height: 8),
                      const Text(
                        'If enabled, anonymised HRV aggregates may be shared to improve future ML models. Raw ECG is never shared.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ).animate().fadeIn(delay: 500.ms),
                      if (!widget.readOnly)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _researchSharingAgreed,
                          onChanged: (value) {
                            setState(() => _researchSharingAgreed = value);
                          },
                          title: const Text(
                            'Allow anonymised research sharing',
                          ),
                        ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.05),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.readOnly)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              )
            else
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _scrolledToBottom ? _agree : null,
                      child: const Text('I Agree & Continue'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _decline,
                      child: const Text('Decline & Exit'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _section({required String title, required List<String> bullets}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.primary,
            fontWeight: FontWeight.bold,
            fontFamily: 'RobotoMono',
          ),
        ),
        const SizedBox(height: 10),
        for (final bullet in bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Icon(Icons.circle, size: 8, color: AppTheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    bullet,
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
