// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';

import '../shared/theme/app_theme.dart';

enum HudToastType { info, success, warning, error }

class HudToast {
  static OverlayEntry? _entry;

  static void show(
    BuildContext context, {
    required String message,
    HudToastType type = HudToastType.info,
    Duration duration = const Duration(milliseconds: 1800),
  }) {
    if (_entry != null && _entry!.mounted) {
      _entry!.remove();
    }

    final overlay = Overlay.of(context, rootOverlay: true);
    final currentEntry = OverlayEntry(
      builder: (ctx) => _HudToastView(message: message, type: type),
    );
    _entry = currentEntry;
    overlay.insert(currentEntry);

    Future.delayed(duration, () {
      if (_entry == currentEntry && _entry!.mounted) {
        _entry!.remove();
        _entry = null;
      }
    });
  }
}

class _HudToastView extends StatelessWidget {
  final String message;
  final HudToastType type;

  const _HudToastView({required this.message, required this.type});

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      HudToastType.success => AppTheme.safe,
      HudToastType.warning => AppTheme.warning,
      HudToastType.error => AppTheme.alert,
      HudToastType.info => AppTheme.primary,
    };

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1427),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.8)),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.15),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

