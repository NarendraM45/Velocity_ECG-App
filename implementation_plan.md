# Master Feature Implementation Plan: ECG-SUAS

This document outlines the systematic implementation of the 12 features requested for the ECG-SUAS application. 

## Strategy
We will implement these features iteratively in the requested priority order. The architectural approach strictly adheres to the requested stack: Flutter, Riverpod 2.0, Isar NoSQL, MQTT over TCP, GoRouter, Firebase Phone Auth, and flutter_animate. The UI will maintain the military HUD/Terminal aesthetic with sharp edges, scanlines, and deep navy (`#080C18`) backgrounds.

> [!IMPORTANT]
> The design language will strictly exclude glassmorphism/frosted effects and will reserve `flutter_animate` only for critical data events and subtle entrance transitions (max 200ms).

---

## Phase 1: Packages & File Structure 

First, we will add the required packages to `pubspec.yaml` and initialize them, followed by running code generation.
- `flutter_local_notifications`
- `home_widget`
- `qr_flutter`
- `mobile_scanner`
- `share_plus`
- `smooth_page_indicator`
- `url_launcher`

## Phase 2: Feature Implementation Sequence

### Feature 1: Connectivity Status Bar (Critical)
*   [NEW] `lib/widgets/connectivity_status_bar.dart` - `PreferredSizeWidget` injected into GoRouter's ShellRoute.
*   [MODIFY] `lib/core/providers/mqtt_provider.dart` - Add `ConnectivityStatusBarController` mapping underlying `MQTTService` states to UI states (cyan pulse, amber blink, flatline red).
*   [MODIFY] `lib/main.dart` - Update GoRouter configuration to persist this bar across all shell routes.

### Feature 2: Smart Alert & Threshold Engine
*   [NEW] `lib/features/alerts/alert_threshold_model.dart` - Isar collection for BPM thresholds.
*   [NEW] `lib/features/alerts/alert_service.dart` - Singleton/Riverpod provider to cross-reference the live BPM stream with thresholds and fire `flutter_local_notifications`.
*   [NEW] `lib/widgets/calm_zone_arc.dart` - The 270° `CustomPainter` arc for the dashboard.
*   [NEW] `lib/features/alerts/threshold_settings_screen.dart` - UI to adjust settings.
*   [MODIFY] Settings screen to link to the threshold screen.

### Feature 3: Anomaly Clip Auto-Save & Replay Mode
*   [NEW] `lib/models/anomaly_clip.dart` - Isar collection storing `List<double>` 10s snapshots.
*   [NEW] `lib/features/anomaly/anomaly_capture_service.dart` - Triggers capture on Arrhythmia != "Normal".
*   [NEW] `lib/features/anomaly/anomaly_clips_screen.dart` & `anomaly_replay_screen.dart`.
*   [MODIFY] History Screen shell/tabs to include Anomaly Clips.

### Feature 4: ECG Session Comparison View
*   [NEW] `lib/features/history/session_compare_screen.dart` - Full-screen painter drawing dual ECGs (cyan vs amber).
*   [MODIFY] `lib/features/history/history_screen.dart` - Add long-press multi-select logic mapping exactly 2 sessions to proceed to comparison.

### Feature 5: Trend Sparklines on History Cards
*   [NEW] `lib/widgets/ecg_sparkline_painter.dart` - Downsamples Isar point arrays to 80 points on a 96x24 canvas.
*   [MODIFY] `EcgSessionCard` (currently in `history_screen.dart`) to render the sparkline layout in place of simple chips.

### Feature 6: Breathing Guide / HRV Training Mode
*   [NEW] `lib/models/breathing_session.dart` - Isar collection.
*   [NEW] `lib/features/breathing/breathing_guide_screen.dart` - 4-1-6 second breathing cycle animation driven by `AnimationController`. Computes real-time Coherence output vs RMSSD.

### Feature 7: ECG Annotation Tool
*   [NEW] `lib/models/ecg_annotation.dart` - Isar collection storing timestamped notes.
*   [MODIFY] `lib/features/monitor/widgets/ecg_painter.dart` - Wrap in `GestureDetector`, handle long presses, compute position mapping, and draw overlaid triangles for existing tags.

### Feature 8: Emergency SOS Overlay
*   [NEW] `lib/features/alerts/emergency_overlay.dart` - Imperative `OverlayEntry` bypassing GoRouter logic on critical timers.
*   [NEW] `lib/features/alerts/emergency_contact_screen.dart` - Settings sub-screen.
*   [MODIFY] `alert_service.dart` - Implement 30s +180BPM persistence logic.

### Feature 9: Onboarding Flow
*   [NEW] `lib/features/onboarding/onboarding_screen.dart` - 3-page `PageView` featuring animated painters and charts.
*   [MODIFY] `main.dart` - Bootstrap `SharedPreferences` to intercept un-onboarded users via the GoRouter `redirect` logic.

### Feature 10: Clinical Light Mode
*   [MODIFY] `lib/shared/theme/app_theme.dart` - Add third set of statically accessible theme colors (`#F5F7FA`, `#0A2463`).
*   [MODIFY] Painters to drop `BlurMaskFilter` dynamically depending on active theme context to ensure crisp "clinical" visuals.

### Feature 11: Secure QR Share
*   [NEW] `lib/features/export/qr_share_service.dart` - Encryption pipeline.
*   [NEW] `lib/features/export/qr_share_screen.dart` - Generates QR view.
*   [MODIFY] Include `MobileScanner` integration logic into History tools.

### Feature 12: UI Polish Pass 
*   [NEW] `lib/widgets/odometer_widget.dart` - Rolling digit animations.
*   [NEW] `lib/widgets/hud_toast.dart` - Custom `OverlayEntry` toasts (Top-dropped).
*   [MODIFY] Dashboard implementation of 0.03 opacity custom painter scanline.
*   [MODIFY] Assorted screen empty states (`History`, `Anomaly Clips`).

---

## User Review Required

> [!WARNING]
> This is a massive feature sprint. Implementing all of this could result in significant structural changes to your GoRouter setup and Isar schema. Because `Isar` depends on codegen, I will strictly remember to run `dart run build_runner build --delete-conflicting-outputs` as requested after schema changes.

## Verification Plan
1.  **Iterative execution:** I will execute and commit feature by feature exactly as instructed.
2.  **Linting:** I will run `flutter analyze` ensuring zero warnings persist.
3.  **UI Layout:** I will verify everything via responsive UI checks.

Does the roadmap look solid for us to begin executing **Feature 1** immediately?
