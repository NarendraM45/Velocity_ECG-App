import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../shared/theme/app_theme.dart';

class ArrhythmiaCard extends ConsumerWidget {
  const ArrhythmiaCard({super.key});

  Color _getColorForClass(String name) {
    switch (name.toLowerCase()) {
      case 'normal':
      case 'n':
        return Colors.green;
      case 'ventricular':
      case 'v':
        return Colors.red;
      case 'supraventricular':
      case 's':
        return Colors.orange;
      case 'fusion':
      case 'f':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mlAsync = ref.watch(mlStreamProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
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
            Expanded(
              child: Center(
                child: mlAsync.when(
                  data: (result) {
                    final color = _getColorForClass(result.arrhythmia);
                    return Column(
                      mainAxisSize: MainAxisSize.min,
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
                        const SizedBox(height: 8),
                        Text(
                          '${(result.confidence * 100).toStringAsFixed(1)}% Confidence',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const CircularProgressIndicator(),
                  error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
