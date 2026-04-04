import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ecg_suas/security/replay_guard.dart';

void main() {
  test('ReplayGuard accepts a fresh nonce once and rejects duplicates/stale packets', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final guard = container.read(replayGuardProvider);
    final now = DateTime.now().millisecondsSinceEpoch;

    final accepted = await guard.validate(
      topic: 'ecg/device/test/vitals',
      message: {
        'nonce': 'abc-123',
        'timestamp_ms': now,
      },
    );
    expect(accepted, isTrue);

    final duplicate = await guard.validate(
      topic: 'ecg/device/test/vitals',
      message: {
        'nonce': 'abc-123',
        'timestamp_ms': now,
      },
    );
    expect(duplicate, isFalse);

    final stale = await guard.validate(
      topic: 'ecg/device/test/vitals',
      message: {
        'nonce': 'different',
        'timestamp_ms': now - 6000,
      },
    );
    expect(stale, isFalse);
  });
}
