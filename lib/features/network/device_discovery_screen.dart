// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/mqtt_service.dart';
import '../../shared/theme/app_theme.dart';
import 'device_discovery_service.dart';

class DeviceDiscoveryScreen extends ConsumerStatefulWidget {
  const DeviceDiscoveryScreen({super.key});

  @override
  ConsumerState<DeviceDiscoveryScreen> createState() =>
      _DeviceDiscoveryScreenState();
}

class _DeviceDiscoveryScreenState extends ConsumerState<DeviceDiscoveryScreen> {
  late Future<List<DiscoveredDevice>> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(deviceDiscoveryServiceProvider).discover();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Device')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: CustomPaint(
                painter: _RadarPainter(),
              ).animate(onPlay: (controller) => controller.repeat()).rotate(
                    duration: 1500.ms,
                  ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<DiscoveredDevice>>(
                future: _future,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppTheme.primary),
                    );
                  }
                  final devices = snapshot.data!;
                  if (devices.isEmpty) {
                    return const Center(
                      child: Text(
                        'No devices discovered within 5 seconds. Enter IP manually in Settings.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: devices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final device = devices[index];
                      return ListTile(
                        tileColor: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: const Icon(Icons.router, color: AppTheme.primary),
                        title: Text(device.deviceName),
                        subtitle: Text('${device.ipAddress}:${device.port}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final navigator = Navigator.of(context);
                          await ref.read(deviceDiscoveryServiceProvider).selectDevice(device);
                          await ref.read(mqttServiceProvider.notifier).reconnect();
                          if (!mounted) return;
                          navigator.pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppTheme.primary.withValues(alpha: 0.5);

    for (var factor = 0.25; factor <= 1.0; factor += 0.25) {
      canvas.drawCircle(center, size.width * factor / 2, paint);
    }

    final sweepPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = SweepGradient(
        colors: [
          AppTheme.primary.withValues(alpha: 0),
          AppTheme.primary.withValues(alpha: 0.4),
        ],
      ).createShader(Offset.zero & size);

    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: size.width / 2),
        -pi / 6,
        pi / 3,
        false,
      )
      ..close();
    canvas.drawPath(path, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
