import 'package:flutter/material.dart';

class OdometerWidget extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final int minDigits;

  const OdometerWidget({
    super.key,
    required this.value,
    this.style,
    this.minDigits = 2,
  });

  @override
  Widget build(BuildContext context) {
    final display = value.toString().padLeft(minDigits, '0');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: display.split('').map((char) {
        return _DigitSlot(
          key: ValueKey('${display}_$char'),
          char: char,
          style: style,
        );
      }).toList(growable: false),
    );
  }
}

class _DigitSlot extends StatelessWidget {
  final String char;
  final TextStyle? style;

  const _DigitSlot({super.key, required this.char, required this.style});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.4),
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
        ),
      ),
    );
  }
}

