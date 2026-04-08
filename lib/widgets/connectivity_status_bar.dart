// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/providers/mqtt_provider.dart';
import '../../core/services/mqtt_service.dart';
import '../../shared/theme/app_theme.dart';

class ConnectivityStatusBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const ConnectivityStatusBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(24.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(mqttStatusProvider);

    Color barColor;
    bool isShimmering = false;
    bool isPulsing = false;

    switch (status.connectionState) {
      case MqttConnectionState.connected:
        barColor = AppTheme.safe;
        isShimmering = true;
        break;
      case MqttConnectionState.reconnecting:
        barColor = AppTheme.warning;
        isPulsing = true;
        break;
      case MqttConnectionState.connecting:
        barColor = AppTheme.warning;
        isPulsing = true;
        break;
      case MqttConnectionState.disconnected:
        barColor = AppTheme.alert;
        break;
    }

    Widget bar = Container(
      width: double.infinity,
      height: 4.0,
      decoration: BoxDecoration(
        color: barColor,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: barColor.withValues(alpha: 0.4),
            blurRadius: 4.0,
            spreadRadius: 1.0,
          ),
        ],
      ),
    );

    if (isShimmering) {
      bar = bar
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: const Duration(seconds: 2),
            color: Colors.white.withValues(alpha: 0.4),
          );
    } else if (isPulsing) {
      bar = bar
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .custom(
            duration: const Duration(milliseconds: 600),
            builder: (context, value, child) {
              return Container(
                width: double.infinity,
                height: 4.0,
                decoration: BoxDecoration(
                  color: barColor.withValues(alpha: 0.3 + 0.7 * value),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: barColor.withValues(alpha: 0.2 + 0.3 * value),
                      blurRadius: 4.0 + 4.0 * value,
                      spreadRadius: 1.0 + value,
                    ),
                  ],
                ),
              );
            },
          );
    }

    return Tooltip(
      message:
          'Cipher: ${status.activeCipher}\nLatency: ${status.latencyMs}ms\nBroker: ${status.brokerIp}:${status.brokerPort}\nTLS: ${status.tlsVerified ? 'verified' : 'not verified'}',
      textStyle: const TextStyle(
        fontFamily: 'RobotoMono',
        color: Colors.white,
        fontSize: 12,
      ),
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
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: status.tlsVerified
                  ? const Icon(
                      Icons.lock,
                      key: ValueKey('lock'),
                      color: AppTheme.safe,
                      size: 14,
                    )
                  : const Icon(
                      Icons.lock_open,
                      key: ValueKey('unlock'),
                      color: AppTheme.warning,
                      size: 14,
                    ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                color: barColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              child: Text(status.connectionState.name.toUpperCase()),
            ),
          ],
        ),
      ),
    );
  }
}
