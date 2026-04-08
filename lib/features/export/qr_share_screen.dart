// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models/ecg_session.dart';
import '../../shared/theme/app_theme.dart';
import 'qr_share_service.dart';

enum QrShareScreenMode { share, scan }

class QrShareScreen extends ConsumerStatefulWidget {
  final QrShareScreenMode mode;
  final EcgSession? session;

  const QrShareScreen.share({super.key, required this.session}) : mode = QrShareScreenMode.share;
  const QrShareScreen.scan({super.key})
      : mode = QrShareScreenMode.scan,
        session = null;

  @override
  ConsumerState<QrShareScreen> createState() => _QrShareScreenState();
}

class _QrShareScreenState extends ConsumerState<QrShareScreen> {
  bool _importing = false;
  bool _handled = false;
  String? _payload;

  @override
  void initState() {
    super.initState();
    if (widget.mode == QrShareScreenMode.share && widget.session != null) {
      _payload = ref.read(qrShareServiceProvider).encodeSession(widget.session!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode == QrShareScreenMode.share ? 'Secure QR Share' : 'Import from QR'),
      ),
      body: widget.mode == QrShareScreenMode.share ? _buildShare(context) : _buildScan(context),
    );
  }

  Widget _buildShare(BuildContext context) {
    final payload = _payload ?? '';
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            ),
            child: QrImageView(
              data: payload,
              size: 280,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Scan this QR on another ECG-SUAS device to import this session snapshot.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: payload));
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Encrypted payload copied.')),
                    );
                  },
                  label: const Text('Copy Payload'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share),
                  onPressed: () => Share.share(payload, subject: 'ECG-SUAS Secure Session QR Payload'),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScan(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: MobileScanner(
            onDetect: (capture) async {
              if (_handled || _importing) return;
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context);
              final code = capture.barcodes.firstOrNull?.rawValue;
              if (code == null || code.isEmpty) return;
              _handled = true;
              setState(() => _importing = true);
              try {
                await ref.read(qrShareServiceProvider).importPayload(code, ref);
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(content: Text('Session imported successfully.')),
                );
                nav.pop();
              } catch (e) {
                _handled = false;
                if (!mounted) return;
                setState(() => _importing = false);
                messenger.showSnackBar(
                  SnackBar(content: Text('Import failed: $e')),
                );
              }
            },
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Text(
            _importing ? 'Importing...' : 'Align QR code inside the frame.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}

