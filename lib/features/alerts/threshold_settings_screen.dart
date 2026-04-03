import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/theme/app_theme.dart';
import 'alert_service.dart';
import 'alert_threshold_model.dart';

class ThresholdSettingsScreen extends ConsumerStatefulWidget {
  const ThresholdSettingsScreen({super.key});

  @override
  ConsumerState<ThresholdSettingsScreen> createState() => _ThresholdSettingsScreenState();
}

class _ThresholdSettingsScreenState extends ConsumerState<ThresholdSettingsScreen> {
  double _lowerBpm = 40;
  double _upperBpm = 120;
  bool _vibEnabled = true;
  bool _notifEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final thresholds = await ref.read(alertThresholdsProvider.future);
    setState(() {
      _lowerBpm = thresholds.lowerBpm.toDouble();
      _upperBpm = thresholds.upperBpm.toDouble();
      _vibEnabled = thresholds.vibrationEnabled;
      _notifEnabled = thresholds.notificationsEnabled;
      _isLoading = false;
    });
  }

  Future<void> _saveConfig() async {
    final newConfig = AlertThresholdModel(
      lowerBpm: _lowerBpm.toInt(),
      upperBpm: _upperBpm.toInt(),
      vibrationEnabled: _vibEnabled,
      notificationsEnabled: _notifEnabled,
    );
    await ref.read(alertServiceProvider).updateThresholds(newConfig);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thresholds saved successfully.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert Thresholds'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Customize the active bounds for triggering medical alerts.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 32),
            
            // Lower BPM
            Text(
              'Bradycardia Threshold (Lower BPM): ${_lowerBpm.toInt()}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _lowerBpm,
              min: 30,
              max: 60,
              divisions: 30,
              label: _lowerBpm.round().toString(),
              activeColor: AppTheme.alert,
              onChanged: (value) => setState(() => _lowerBpm = value),
            ),
            const SizedBox(height: 24),
            
            // Upper BPM
            Text(
              'Tachycardia Threshold (Upper BPM): ${_upperBpm.toInt()}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _upperBpm,
              min: 100,
              max: 200,
              divisions: 100,
              label: _upperBpm.round().toString(),
              activeColor: AppTheme.alert,
              onChanged: (value) => setState(() => _upperBpm = value),
            ),
            const SizedBox(height: 48),

            SwitchListTile(
              title: const Text('Haptic Feedback'),
              subtitle: const Text('Vibrate device heavily during critical alerts'),
              value: _vibEnabled,
              activeColor: AppTheme.primary,
              onChanged: (value) => setState(() => _vibEnabled = value),
            ),
            
            SwitchListTile(
              title: const Text('Local Notifications'),
              subtitle: const Text('Show a system notification allowing lock-screen bypass'),
              value: _notifEnabled,
              activeColor: AppTheme.primary,
              onChanged: (value) => setState(() => _notifEnabled = value),
            ),

            const Spacer(),
            ElevatedButton(
              onPressed: _saveConfig,
              clipBehavior: Clip.antiAlias,
              child: const Text('SAVE THRESHOLDS'),
            )
          ],
        ),
      ),
    );
  }
}
