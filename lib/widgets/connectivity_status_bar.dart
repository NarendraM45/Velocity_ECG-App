import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/providers/mqtt_provider.dart';
import '../../core/services/mqtt_service.dart';
import '../../shared/theme/app_theme.dart';

class ConnectivityStatusBar extends ConsumerWidget implements PreferredSizeWidget {
  const ConnectivityStatusBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(24.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(mqttStatusProvider);

    Color barColor;
    bool isShimmering = false;
    bool isBlinking = false;
    bool showFlatline = false;

    switch (status.connectionState) {
      case MqttConnectionState.connected:
        barColor = AppTheme.primary;
        isShimmering = true;
        break;
      case MqttConnectionState.reconnecting:
      case MqttConnectionState.connecting:
        barColor = AppTheme.warning;
        isBlinking = true;
        break;
      case MqttConnectionState.disconnected:
        barColor = AppTheme.alert;
        showFlatline = true;
        break;
    }

    Widget bar = Container(
      width: double.infinity,
      height: 4.0,
      decoration: BoxDecoration(
        color: barColor,
        boxShadow: [
          BoxShadow(
            color: barColor.withValues(alpha: 0.5),
            blurRadius: 4.0,
            spreadRadius: 1.0,
          ),
        ],
      ),
    );

    if (isShimmering) {
      bar = bar
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(duration: const Duration(seconds: 2), color: Colors.white.withValues(alpha: 0.5));
    } else if (isBlinking) {
      bar = bar
          .animate(onPlay: (controller) => controller.repeat())
          .fade(duration: const Duration(milliseconds: 500), begin: 0.3, end: 1.0);
    } else if (showFlatline) {
      bar = Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          bar,
          Positioned(
            child: const Icon(Icons.show_chart, color: AppTheme.alert, size: 16)
                .animate()
                .scale(duration: const Duration(milliseconds: 200)),
          ),
        ],
      );
    }

    return Tooltip(
      message:
          'Cipher: ${status.activeCipher}\nLatency: ${status.latencyMs}ms\nBroker: ${status.brokerIp}:${status.brokerPort}\nTLS: ${status.tlsVerified ? 'verified' : 'not verified'}',
      textStyle: const TextStyle(fontFamily: 'RobotoMono', color: Colors.white, fontSize: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF080C18),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      triggerMode: TooltipTriggerMode.longPress,
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Expanded(child: bar),
            const SizedBox(width: 8),
            if (status.tlsVerified)
              const Icon(Icons.lock, color: AppTheme.safe, size: 14)
            else
              const Icon(Icons.lock_open, color: AppTheme.warning, size: 14),
            const SizedBox(width: 6),
            Text(
              status.connectionState.name.toUpperCase(),
              style: TextStyle(
                color: barColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
