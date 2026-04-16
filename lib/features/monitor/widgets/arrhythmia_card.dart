import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../core/models/ml_result.dart';

class ArrhythmiaCard extends ConsumerWidget {
  const ArrhythmiaCard({super.key});

  Color _getColorForClass(String name) {
    switch (name.toLowerCase()) {
      case 'normal':
      case 'n':
        return AppTheme.safe;
      case 'ventricular':
      case 'v':
        return AppTheme.alert;
      case 'supraventricular':
      case 's':
        return Colors.orange;
      case 'fusion':
      case 'f':
        return Colors.yellow;
      case 'unknown':
      case 'q':
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mlAsync = ref.watch(mlStreamProvider);
    final isLeadsOff = ref.watch(
      vitalsStreamProvider.select((v) => v.valueOrNull?.leadsOff ?? false),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.textSecondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.biotech,
                      color: AppTheme.textSecondary,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'ARRHYTHMIA ML',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.textSecondary,
                      letterSpacing: 2,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: _buildBody(context, isLeadsOff, mlAsync),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    bool isLeadsOff,
    AsyncValue<MLResult> mlAsync,
  ) {
    if (isLeadsOff) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.electrical_services, color: AppTheme.textSecondary, size: 28),
          const SizedBox(height: 8),
          const Text(
            "NO SIGNAL",
            style: TextStyle(
              color: AppTheme.alert,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      );
    }

    if (!mlAsync.hasValue || mlAsync.value == null) {
      return const CircularProgressIndicator();
    }

    final result = mlAsync.value!;
    final color = _getColorForClass(result.arrhythmia);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            result.arrhythmia.toUpperCase(),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${(result.confidence * 100).toStringAsFixed(1)}% Confidence',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        _buildProbBars(result.probs),
        const SizedBox(height: 10),
        _LastUpdatedText(timestampMs: result.timestampMs),
      ],
    );
  }

  Widget _buildProbBars(Map<String, double> probs) {
    const classes = ['N', 'S', 'V', 'F', 'Q'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children:
          classes.map((c) {
            final val = probs[c] ?? 0.0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 30,
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 12,
                    height: 30 * val.clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      color: _getColorForClass(c),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  c,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          }).toList(),
    );
  }
}

class _LastUpdatedText extends StatefulWidget {
  final int timestampMs;
  const _LastUpdatedText({required this.timestampMs});
  @override
  State<_LastUpdatedText> createState() => _LastUpdatedTextState();
}

class _LastUpdatedTextState extends State<_LastUpdatedText> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine the difference, fall back to 0 if time is skewed
    final now = DateTime.now().millisecondsSinceEpoch;
    int diff = now - widget.timestampMs;
    // If the server timestamp is somehow in the future, just clamp to 0
    if (diff < 0) diff = 0;
    final sec = (diff / 1000).toInt();

    return Text(
      'Updated ${sec}s ago',
      style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
    );
  }
}
