// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';

class OdometerWidget extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final int fixedDigits;

  const OdometerWidget({
    super.key,
    required this.value,
    this.style,
    this.fixedDigits = 3,
  });

  @override
  Widget build(BuildContext context) {
    final display = value.toString().padLeft(fixedDigits, '0');
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: fixedDigits * 22.0),
      child: ClipRect(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: display
              .split('')
              .map((char) {
                return _DigitSlot(char: char, style: style);
              })
              .toList(growable: false),
        ),
      ),
    );
  }
}

class _DigitSlot extends StatelessWidget {
  final String char;
  final TextStyle? style;

  const _DigitSlot({required this.char, required this.style});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(
          char,
          key: ValueKey(char),
          textAlign: TextAlign.center,
          style: style,
          overflow: TextOverflow.clip,
        ),
      ),
    );
  }
}
