// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/theme/app_theme.dart';
import 'caregiver_service.dart';

class CaregiverSetupScreen extends ConsumerStatefulWidget {
  const CaregiverSetupScreen({super.key});

  @override
  ConsumerState<CaregiverSetupScreen> createState() => _CaregiverSetupScreenState();
}

class _CaregiverSetupScreenState extends ConsumerState<CaregiverSetupScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(caregiverServiceProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caregiver Network'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Patient Mode'),
            Tab(text: 'Caregiver Mode'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FutureBuilder<String?>(
            future: service.getFcmToken(),
            builder: (context, snapshot) {
              final token = snapshot.data ?? '';
              final code = token.isEmpty ? '------' : service.pairingCodeForToken(token);
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Pairing code: $code', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    if (token.isNotEmpty)
                      QrImageView(
                        data: token,
                        size: 220,
                        backgroundColor: Colors.white,
                      ),
                    const SizedBox(height: 16),
                    Expanded(child: _peerList()),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _codeController,
                  decoration: const InputDecoration(labelText: 'Patient pairing code'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tokenController,
                  decoration: const InputDecoration(labelText: 'Patient FCM token'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await service.savePeer(
                        CaregiverPeer(
                          code: _codeController.text.trim().toUpperCase(),
                          token: _tokenController.text.trim(),
                        ),
                      );
                      if (!mounted) return;
                      setState(() {});
                    },
                    child: const Text('Subscribe'),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(child: _peerList()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _peerList() {
    final service = ref.read(caregiverServiceProvider);
    return FutureBuilder<List<CaregiverPeer>>(
      future: service.getPeers(),
      builder: (context, snapshot) {
        final peers = snapshot.data ?? const <CaregiverPeer>[];
        return ListView.separated(
          itemCount: peers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final peer = peers[index];
            return ListTile(
              tileColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(peer.code),
              subtitle: Text(
                peer.token,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                onPressed: () async {
                  await service.removePeer(peer.code);
                  if (!mounted) return;
                  setState(() {});
                },
                icon: const Icon(Icons.delete_outline, color: AppTheme.alert),
              ),
            );
          },
        );
      },
    );
  }
}

class CaregiverAlertDetailScreen extends StatelessWidget {
  const CaregiverAlertDetailScreen({
    super.key,
    required this.patientName,
    required this.alertType,
    required this.bpm,
    required this.timestamp,
    required this.phoneNumber,
  });

  final String patientName;
  final String alertType;
  final int bpm;
  final DateTime timestamp;
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caregiver Alert')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(patientName, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text('Alert type: $alertType'),
            Text('BPM: $bpm'),
            Text('Timestamp: ${timestamp.toLocal()}'),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => launchUrl(Uri.parse('tel:$phoneNumber')),
              icon: const Icon(Icons.call_outlined),
              label: const Text('Call Patient'),
            ),
          ],
        ),
      ),
    );
  }
}
