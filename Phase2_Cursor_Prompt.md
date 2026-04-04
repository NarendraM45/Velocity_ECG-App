# ECG-SUAS Phase 2 — Security Hardening + Advanced Features
### Cursor Composer Agent Prompt (Paste as first message in a NEW Composer session)
### Prerequisites: Phase 1 prompt must be fully completed before starting this session.

---

## 🧠 AGENT CONTEXT

You are continuing development of **ECG-SUAS** — a medical-grade Flutter ECG telemetry app. Phase 1 features are already implemented. This session covers **security hardening** (closing gaps against the paper's three-layer model) and **advanced feature expansion**.

### Existing Stack (unchanged — DO NOT modify):
- Flutter + Riverpod 2.0 + Isar NoSQL + MQTT over TCP + GoRouter
- Firebase Phone Auth + flutter_animate + AES-256-GCM + ASCON-128
- All Phase 1 features: ConnectivityStatusBar, AlertEngine, AnomalyClips, Breathing, Comparison, Sparklines, Annotations, Emergency SOS, Onboarding, QR Share, Themes

### Design Language (strictly enforce):
- Background: `#080C18`, Primary: `AppTheme.primary` (cyan), Alert: `AppTheme.alert` (coral/red)
- HUD/Terminal aesthetic. NO glassmorphism. Sharp edges, monospace data.
- Animations only on DATA EVENTS — max 200ms entrance transitions.

### Agent Rules:
1. Work feature by feature in the exact order listed.
2. Read existing files BEFORE writing any new code.
3. All new Isar models → `lib/models/` + run `dart run build_runner build --delete-conflicting-outputs` after.
4. All new providers → `lib/providers/`.
5. Never hardcode colors — always `AppTheme.*` tokens.
6. Confirm each feature with: `✅ PHASE 2 Feature [N] complete — [name]`

---

## PART A — SECURITY HARDENING (Do these FIRST — highest priority)

---

### SEC-1 — TLS 1.3 Enforcement on MQTT Transport

**Gap being closed:** Paper states TLS 1.3 / WSS but app currently uses plain MQTT over TCP with no encryption at the transport layer.

**Certificate source:** The TLS certificate is already provisioned on the broker server by the infrastructure owner. The CA certificate file (`ca.crt` or equivalent) has been obtained from them and must be dropped into `assets/certs/broker_ca.crt` before running this feature. Do NOT generate a new certificate — use the existing one from the live server.

**Instructions:**
1. Open the existing MQTT client file (likely `lib/services/mqtt_service.dart` or similar).
2. Upgrade the connection to use `MqttServerClient` with TLS:
   ```dart
   client.secure = true;
   client.securityContext = SecurityContext.defaultContext;
   ```
3. Create `lib/security/tls_config.dart`:
   - Load the CA certificate from Flutter assets (`assets/certs/broker_ca.crt`).
   - Add `assets/certs/` to `pubspec.yaml` assets section.
   - Set `client.securityContext.setTrustedCertificatesBytes(certBytes)`.
   - Add an `onBadCertificate` callback that **rejects** (returns false) any cert not matching the pinned CA — this is certificate pinning against the known broker cert.
4. Add a `CertificateValidationException` custom exception in `lib/security/exceptions.dart`.
5. When cert validation fails:
   - Log the failure with timestamp to Isar (`SecurityAuditLog` model — create it).
   - Show the HudToast (from Phase 1) with red border: "TLS Certificate mismatch — connection blocked".
   - Do NOT connect.
6. In `ConnectivityStatusBarController` (Phase 1), add a `tlsVerified` boolean field. Show a padlock icon on the status bar only when `tlsVerified == true`.
7. The `assets/certs/broker_ca.crt` file is the real CA cert from the live broker. Add a comment at the top of `tls_config.dart` explaining that this file must be replaced if the broker cert is ever rotated.
8. Document the broker TLS setup in a new file `docs/BROKER_TLS_SETUP.md`:
   - The broker is a Linux server running a Python-based MQTT broker with TLS already configured.
   - Document how to extract the CA cert from an existing server (`openssl s_client -connect <host>:<port> -showcerts`).
   - How to verify the cert loaded in Flutter matches the broker using `openssl x509 -in broker_ca.crt -text -noout`.
   - How to copy the CA cert into the Flutter assets folder.

---

### SEC-2 — Per-Session Ephemeral Key Rotation (AES-256-GCM)

**Gap being closed:** Current implementation uses a static AES key. If the key is extracted, all historical sessions are decryptable.

**Instructions:**
1. Create `lib/security/session_key_manager.dart`:
   - On each new MQTT connection, generate a fresh 256-bit AES-GCM key using `dart:typed_data` + `package:pointycastle` (add to pubspec if not present).
   - Derive the session key using HKDF: `HKDF(inputKey: deviceBoundKey, salt: sessionTimestamp, info: "ecg-suas-session")`.
   - Store the current session key in memory only — NEVER persist to Isar or SharedPreferences.
   - Expose `currentSessionKey` and `rotateKey()` methods.
2. Hook `rotateKey()` into the MQTT reconnection flow — every new connection = new session key.
3. The `SecurityAuditLog` Isar model (from SEC-1) should log each key rotation with timestamp (log the event, NOT the key itself).
4. In the Security Overlay panel on the Dashboard (Phase 1), add a "Session Key Age" readout showing how many minutes the current key has been active.
5. Add automatic key rotation every 30 minutes even without reconnection — use a `Timer.periodic` in `SessionKeyManager`.

---

### SEC-3 — MQTT Replay Attack Prevention

**Gap being closed:** No nonce/timestamp validation means an attacker can capture and replay MQTT packets.

**Instructions:**
1. Create `lib/security/replay_guard.dart`:
   - Maintain an in-memory `Set<String>` of seen message nonces (max 1000 entries, use a circular eviction strategy).
   - Each incoming MQTT message payload must contain a `nonce` (UUID v4) and `timestamp_ms` field in its JSON.
   - Reject messages where: `abs(DateTime.now().millisecondsSinceEpoch - timestamp_ms) > 5000` (5-second window).
   - Reject messages where the nonce already exists in the seen set.
   - On rejection: log to `SecurityAuditLog`, emit a `ReplayAttackDetectedEvent` on a broadcast stream.
2. Integrate `ReplayGuard.validate(message)` into the MQTT message handler before any processing.
3. On `ReplayAttackDetectedEvent`:
   - Show HudToast: "⚠ Replay packet detected and blocked" with amber border.
   - Increment a `blockedPackets` counter visible in the Security Overlay.
4. Add a comment in `docs/ESP32_FIRMWARE_NOTES.md` explaining that the ESP32 must include `nonce` (UUID) and `timestamp_ms` in every JSON payload. The app will silently drop packets without these fields.

---

### SEC-4 — ESP32 Hardware Attestation Verification

**Gap being closed:** App never verifies hardware identity — a rogue ESP32 could connect and inject fake ECG data.

> ⚠️ **DEVELOPMENT ORDER NOTICE — READ BEFORE IMPLEMENTING:**
> eFuse is a one-time-write hardware register. Once burned, it cannot be changed and the key is permanently tied to that specific chip. Therefore, eFuse provisioning happens ONLY at the end of the project after all firmware and app logic is finalized and tested. During development, the HMAC key is stored in ESP32 NVS flash (not eFuse) so it can be updated freely. The app-side code written here must work identically regardless of whether the key is in NVS or eFuse — the ESP32 firmware is responsible for where it reads the key from. The Flutter code does not change between dev and production.
>
> **Dev phase:** ESP32 reads HMAC key from NVS (changeable).
> **Production phase:** ESP32 reads HMAC key from eFuse (permanent, locked).
> The app-side attestation logic is identical in both phases.

**Instructions:**
1. Create `lib/security/device_attestation_service.dart`:
   - On first connection (after device binding), perform a challenge-response:
     - App generates a random 32-byte challenge, publishes it to MQTT topic `ecg/challenge/{deviceId}`.
     - Expects a response on `ecg/attestation/{deviceId}` within 3 seconds containing: HMAC-SHA256 of (challenge + deviceId) signed with the hardware-bound key stored on the ESP32 (NVS during dev, eFuse in production).
     - Verify the HMAC using the known device public key stored in Isar (`DeviceBinding` model — check if existing, create if not).
   - If attestation passes: set `deviceAttested = true` in Riverpod state.
   - If attestation fails or times out: disconnect immediately, show full-screen warning (reuse Emergency Overlay structure from Phase 1), log to `SecurityAuditLog`.
2. In the Security Overlay panel on Dashboard, add an "ESP32 Attestation" row:
   - Green checkmark + "Hardware verified" when attested.
   - Red X + "Unverified device" when not attested.
3. The "Reset Device Binding" button in Settings (existing) must also clear the stored device public key and force re-attestation on next connection.
4. Add `docs/ESP32_ATTESTATION_SETUP.md` with two-phase documentation:
   - **Phase 1 — Development:** How to store the HMAC key in NVS using `nvs_flash` and update it freely.
   - **Phase 2 — Production (eFuse):** How to burn the key to eFuse once firmware is finalized. Include the warning that this is irreversible. Explain the `esp_efuse_write_key` API and that this step must only happen after full end-to-end testing is complete.

---

### SEC-5 — Biometric Authentication Gate (Fingerprint + Face ID/Face Unlock)

**Gap being closed:** Phone OTP authenticates the SIM, not the person. No biometric identity layer exists.

**Instructions:**
1. Add to `pubspec.yaml`:
   ```yaml
   local_auth: ^2.3.0
   ```
2. Add required permissions:
   - **Android** `android/app/src/main/AndroidManifest.xml`:
     ```xml
     <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
     <uses-permission android:name="android.permission.USE_FINGERPRINT"/>
     ```
   - **iOS** `ios/Runner/Info.plist`:
     ```xml
     <key>NSFaceIDUsageDescription</key>
     <string>ECG-SUAS uses Face ID to protect your health data.</string>
     ```
3. Create `lib/features/auth/biometric_service.dart`:
   - Method `Future<BiometricResult> authenticate({required String reason})`.
   - Always set `biometricOnly: true` and `stickyAuth: true`.
   - Check available biometrics — if `BiometricType.strong` is not available, fall back to device PIN/pattern (do NOT silently skip auth).
   - Return enum: `BiometricResult.success`, `.failure`, `.notAvailable`, `.notEnrolled`.
4. Create `lib/features/auth/biometric_gate_screen.dart`:
   - Full dark screen with a glowing fingerprint icon (SVG or flutter_animate pulsing icon).
   - "Authenticate to access ECG-SUAS" in monospace typography.
   - Auto-triggers biometric prompt on screen load.
   - On `notEnrolled`: show instructions to set up biometrics in device settings, with a `url_launcher` deep link to the device biometrics settings page.
   - On `notAvailable`: allow PIN fallback with a warning shown in HudToast: "Strong biometrics unavailable — PIN used".
5. **Three trigger points** for biometric auth — create a `BiometricGuard` mixin/wrapper:
   - **App cold start:** GoRouter redirect checks `biometricAuthRequired` in Riverpod. If true (always), route to `BiometricGateScreen` BEFORE the main shell. Only after success route to Dashboard.
   - **Background resume:** In `AppLifecycleObserver` (create `lib/services/app_lifecycle_observer.dart`), detect `AppLifecycleState.resumed`. If the app was in background for > 5 minutes (compare timestamps), push `BiometricGateScreen` on top of current route.
   - **Sensitive actions:** Wrap PDF export, QR share, and Anomaly Clips viewing with a `BiometricGuard.protect(context, action)` call that silently re-authenticates before proceeding.
6. In Settings screen, add a "Biometric Lock" toggle (saved to SharedPreferences). If disabled, show a warning: "Disabling biometric lock reduces data security. Are you sure?" with a confirmation dialog.
7. Add `biometricAuthTimestamp` to Riverpod state — used to calculate the 5-minute background timeout.

---

## PART B — ADVANCED FEATURES

---

### FEAT-1 — 7-Day / 30-Day HRV Trend Chart

**Goal:** Visualize SDNN and RMSSD trends over time — the most-requested feature in competitor reviews.

**Instructions:**
1. Add to `pubspec.yaml`:
   ```yaml
   fl_chart: ^0.69.0
   ```
2. Create `lib/features/analytics/hrv_trend_screen.dart`:
   - Top row: `SegmentedButton` with "7 days" / "30 days" / "90 days" options.
   - Two line charts stacked vertically (using `fl_chart`'s `LineChart`):
     - Chart 1: SDNN over time (cyan line, `AppTheme.primary`).
     - Chart 2: RMSSD over time (coral line, `AppTheme.alert`).
   - X-axis: dates. Y-axis: ms values.
   - Both charts share the same x-axis date range.
   - Add a horizontal dashed "baseline" line on each chart — the user's personal resting baseline (from FEAT-2 below). Color it amber.
   - On tap of any data point: show a tooltip card with: date, SDNN value, RMSSD value, session classification label.
3. Create `lib/features/analytics/hrv_analytics_service.dart`:
   - Queries Isar sessions for the selected time range.
   - Computes 3-day rolling average for smoothing (reduce noise in the chart).
   - Returns `HrvTrendData` object with `List<FlSpot>` for each metric.
4. Create `lib/features/analytics/stat_summary_bar.dart`:
   - A horizontal row of 4 metric chips: Avg SDNN, Avg RMSSD, Best HRV Day, Trend Direction (▲/▼ with color).
   - Appears above the charts.
5. Add "HRV Trends" as a navigation entry in the app — either a bottom nav tab or a card on the Dashboard tapping into this screen.

---

### FEAT-2 — Resting HR Baseline Calibration

**Goal:** Personalise all alerts and analytics to the user's own physiological normal, not a generic threshold.

**Instructions:**
1. Create `lib/models/user_baseline.dart` — Isar model:
   - `restingHR` (double), `sdnnBaseline` (double), `rmssdBaseline` (double).
   - `calibrationStartDate` (DateTime), `calibrationEndDate` (DateTime).
   - `isCalibrated` (bool), `sessionCount` (int — how many sessions contributed).
2. Create `lib/features/analytics/baseline_calibration_service.dart`:
   - After 7 sessions are recorded in Isar, auto-trigger calibration.
   - Calibration: take the median (not mean — more robust to outliers) resting HR, SDNN, and RMSSD across those 7 sessions.
   - Save to `UserBaseline` in Isar.
   - Emit a `BaselineReadyEvent` that the Dashboard and Alert Engine both listen to.
3. When `BaselineReadyEvent` fires:
   - Show a HudToast: "Baseline calibrated — alerts now personalised to your physiology."
   - Update the Alert Engine (`alert_service.dart` from Phase 1) to use `UserBaseline.restingHR ± 20%` as the new default threshold instead of the generic 40–180 BPM range.
   - Update the Calm Zone Arc (Phase 1) to use baseline-relative thresholds.
4. In Settings, add a "Recalibrate Baseline" button — clears existing `UserBaseline` and restarts the 7-session collection.
5. Add a "Not yet calibrated" state to the HRV Trends chart (FEAT-1) — show a cyan info banner: "Complete 7 sessions to establish your personal baseline" with a progress indicator (e.g., "3 / 7 sessions").

---

### FEAT-3 — ESP32 Auto-Discovery via mDNS

**Goal:** Replace manual IP entry with automatic zero-config network discovery.

**Instructions:**
1. Add to `pubspec.yaml`:
   ```yaml
   multicast_dns: ^0.3.2
   ```
2. Add permissions:
   - **Android** `AndroidManifest.xml`: `<uses-permission android:name="android.permission.CHANGE_WIFI_MULTICAST_STATE"/>`
3. Create `lib/features/network/device_discovery_service.dart`:
   - Scan for mDNS service type `_mqtt._tcp.local` on the local network.
   - Return a `List<DiscoveredDevice>` with: `deviceName`, `ipAddress`, `port`, `rssi` (signal strength if available).
   - Timeout after 5 seconds if no devices found.
4. Create `lib/features/network/device_discovery_screen.dart`:
   - Displayed when the user taps "Find Device" in Settings (replace or augment the manual IP input).
   - Shows a scanning animation (radar sweep — a `CustomPainter` arc rotating 360° every 1.5s).
   - Lists discovered devices as cards: device name, IP, signal strength bars.
   - On tap of a device card: auto-fills the broker IP in MQTT config, saves to Isar, triggers reconnect (existing logic from Phase 1 Settings).
   - "Enter IP manually" fallback button that reveals the existing IP text field.
5. On Settings screen: replace the plain IP text field with a row containing the text field + a "Scan" icon button that navigates to `DeviceDiscoveryScreen`.
6. Add `docs/ESP32_MDNS_SETUP.md` explaining the Arduino/ESP-IDF mDNS configuration needed on the ESP32 side to broadcast `_mqtt._tcp.local`.

---

### FEAT-4 — Connection Quality Metrics Panel

**Goal:** Show packet loss %, jitter ms, and MQTT drop rate alongside existing latency — making the security overlay a true diagnostics panel.

**Instructions:**
1. Create `lib/services/connection_quality_monitor.dart` — a Riverpod `AsyncNotifier`:
   - **Latency:** existing ping measurement (already in Phase 1).
   - **Jitter:** standard deviation of the last 20 latency samples. `jitter = stdDev(latencySamples)`.
   - **Packet loss %:** maintain a sliding window of 100 expected vs received MQTT messages. `lossRate = (expected - received) / expected * 100`.
   - **Message throughput:** messages per second, computed over a 5s window.
   - Expose a `ConnectionQualityScore` (0–100) = weighted formula: `100 - (lossRate * 2) - (jitter / 5) - (latency / 10)`, clamped to [0, 100].
2. Update the Security & Network Overlay panel on Dashboard:
   - Replace existing simple latency display with a full grid:
     ```
     Latency    Jitter     Packet Loss   Throughput
     12 ms      2.1 ms     0.0%          62 msg/s
     ```
   - Add a "Quality Score" arc (0–100) in the top-right corner of the panel using `CustomPainter`. Color: green >80, amber 50–80, red <50.
3. Log connection quality snapshots every 60 seconds to a `ConnectionQualityLog` Isar model for historical diagnostics.
4. In the HRV Trends screen (FEAT-1), add a secondary chart toggle: "Show connection quality overlay" — displays a thin bar at the bottom of the chart showing quality score over time, helping correlate bad data quality with poor HRV readings.

---

### FEAT-5 — Informed Consent & Data Disclaimer Flow

**Goal:** Required for health app store compliance and medical ethics. Logs user consent with timestamp.

**Instructions:**
1. Create `lib/models/consent_record.dart` — Isar model:
   - `consentGivenAt` (DateTime), `consentVersion` (String, e.g., "1.0"), `userPhone` (String), `dataUsageAgreed` (bool), `researchSharingAgreed` (bool — optional, defaults false).
2. Create `lib/features/auth/consent_screen.dart`:
   - Shown once after profile setup on first launch (before onboarding in Phase 1, or as part of it).
   - Three sections using a scrollable `Column`:
     1. **"What data we collect"** — bullet points: ECG waveforms, HRV metrics, device ID, session timestamps. No location, no contacts, no camera.
     2. **"How it's stored"** — all data is stored locally on-device only (Isar). Not uploaded to any server. MQTT data goes only to your configured local broker.
     3. **"Research sharing (optional)"** — an optional toggle. If enabled, anonymised HRV aggregates (no raw ECG) may be shared to improve ML models. Defaults OFF.
   - Two buttons: "I Agree & Continue" (saves `ConsentRecord` to Isar, marks `consentGiven` in SharedPreferences) and "Decline & Exit" (calls `SystemNavigator.pop()`).
   - Consent cannot be skipped — the "Agree" button is disabled until the user scrolls to the bottom of the text (track scroll position with `ScrollController`).
3. In GoRouter redirect logic: if `consentGiven == false`, route to `ConsentScreen` before anything else (even before onboarding).
4. In Settings, add "View Consent & Privacy Policy" tile that shows a read-only version of the consent screen.
5. Add "Withdraw Consent" option in Settings — shows a confirmation dialog, then clears ALL Isar data (sessions, annotations, anomaly clips, baseline), clears SharedPreferences, and routes back to ConsentScreen.

---

### FEAT-6 — Offline Buffering with Auto-Sync

**Goal:** If MQTT drops mid-session, continue recording locally and auto-sync when reconnected.

**Instructions:**
1. Create `lib/models/offline_buffer_frame.dart` — Isar model:
   - `sessionId` (String), `timestampMs` (int), `rawPoints` (List<double>), `bpm` (int), `synced` (bool, default false).
2. Create `lib/services/offline_buffer_service.dart`:
   - Listens to MQTT connection state from `ConnectivityStatusBarController`.
   - When MQTT disconnects mid-session: switch the ECG data sink from the live stream to `OfflineBufferService.write(frame)` — persist every incoming frame to Isar with `synced: false`.
   - When MQTT reconnects: read all unsynced frames from Isar (ordered by `timestampMs`), re-publish them to the MQTT topic `ecg/buffered/{sessionId}` in batches of 50, mark each as `synced: true` after acknowledgement.
3. On the Dashboard, when in offline buffering mode:
   - Show a persistent amber banner below the Connectivity Status Bar: "Recording offline — [N] frames buffered".
   - The ECG waveform continues to draw normally from the local buffer.
   - The Live Pulse Indicator (beating heart icon) switches to an amber color instead of cyan.
4. After sync completes: show HudToast: "[N] frames synced to broker" and dismiss the amber banner.
5. Add a "Buffered Frames" counter to Settings diagnostics section showing total unsynced frames currently stored.

---

### FEAT-7 — Multi-User / Caregiver Alert Mode

**Goal:** A second device (caregiver's phone) receives push alerts when the patient's HR crosses thresholds.

**Instructions:**
1. Add to `pubspec.yaml`:
   ```yaml
   firebase_messaging: ^15.0.0
   firebase_core: ^3.0.0
   ```
2. Create `lib/features/caregiver/caregiver_service.dart`:
   - On first setup, generate a FCM token and display it as a 6-digit pairing code (hash of FCM token, display only the first 6 hex chars).
   - The caregiver enters this code on their device to subscribe to alerts.
   - When `AlertTriggeredEvent` fires (from Phase 1 `alert_service.dart`), call the FCM HTTP v1 API to push a notification to the paired caregiver's FCM token.
   - Notification payload: `{ title: "⚠ ECG Alert — [PatientName]", body: "HR [X] BPM at [time]", data: { sessionId, bpm, classification } }`.
3. Create `lib/features/caregiver/caregiver_setup_screen.dart`:
   - "Patient Mode" tab: shows the pairing code and a QR code of the FCM token.
   - "Caregiver Mode" tab: a text field to enter a patient's pairing code + a "Subscribe" button.
   - List of currently paired caregivers/patients with a remove button.
4. Caregiver device receives the FCM notification and taps it to open a read-only `CaregiverAlertDetailScreen` showing: patient name, alert type, BPM, timestamp, and a "Call Patient" button (`url_launcher` tel: link).
5. In Settings, add a "Caregiver Network" tile navigating to `CaregiverSetupScreen`.
6. Add `docs/FIREBASE_SETUP.md` explaining:
   - How to create a Firebase project and download `google-services.json` / `GoogleService-Info.plist`.
   - How to enable FCM and configure the HTTP v1 API key.
   - The caregiver mode is entirely optional — the app works fully without Firebase configured.

---

### FEAT-8 — FHIR R4 Health Data Export

**Goal:** Export session data as a FHIR R4 `Observation` resource — making ECG data readable by hospital systems and doctor EHR software.

**Instructions:**
1. Create `lib/features/export/fhir_export_service.dart`:
   - Method: `String generateFhirObservation(EcgSession session)` — returns a JSON string.
   - FHIR R4 `Observation` structure (no external package needed — pure JSON construction):
     ```json
     {
       "resourceType": "Observation",
       "status": "final",
       "category": [{"coding": [{"system": "http://terminology.hl7.org/CodeSystem/observation-category", "code": "vital-signs"}]}],
       "code": {"coding": [{"system": "http://loinc.org", "code": "11524-6", "display": "ECG Study"}]},
       "subject": {"display": "[PatientName]"},
       "effectiveDateTime": "[ISO8601 timestamp]",
       "component": [
         {"code": {"coding": [{"code": "8867-4", "display": "Heart rate"}]}, "valueQuantity": {"value": [avgBpm], "unit": "beats/min"}},
         {"code": {"coding": [{"code": "80404-7", "display": "SDNN"}]}, "valueQuantity": {"value": [sdnn], "unit": "ms"}},
         {"code": {"coding": [{"code": "80406-2", "display": "RMSSD"}]}, "valueQuantity": {"value": [rmssd], "unit": "ms"}},
         {"code": {"coding": [{"code": "59118-3", "display": "Rhythm"}]}, "valueString": "[classificationLabel]"}
       ]
     }
     ```
   - Include all fields from the Isar session record.
2. In the existing Reports/Export screen, add a "Export as FHIR R4" button alongside the existing PDF export.
3. On tap: generate the FHIR JSON, write to a temp file named `ecg_session_[sessionId]_fhir.json`, share via `share_plus` (already in pubspec from Phase 1).
4. In the session detail view and anomaly replay screen, also add a FHIR export option.
5. Add a note in `docs/FHIR_EXPORT_NOTES.md` explaining:
   - What FHIR R4 is and why it matters for clinical workflows.
   - The LOINC codes used and their meanings.
   - How a receiving clinician can import this JSON into Epic, Cerner, or Apple Health.

---

### FEAT-9 — Security Audit Log Viewer

**Goal:** Give power users full visibility into every security event — reinforcing the "military-grade" brand.

**Instructions:**
(Note: `SecurityAuditLog` Isar model was created in SEC-1. This feature builds the UI for it.)

1. Create `lib/features/security/security_audit_screen.dart`:
   - Full screen list of `SecurityAuditLog` entries from Isar, ordered newest-first.
   - Each entry card shows: timestamp, event type (color-coded chip), description, severity level (INFO / WARN / CRITICAL).
   - Event types and their colors:
     - `KEY_ROTATION` → cyan (info)
     - `TLS_VERIFIED` → green (success)
     - `TLS_FAILED` → red (critical)
     - `REPLAY_BLOCKED` → amber (warning)
     - `ATTESTATION_PASS` → green
     - `ATTESTATION_FAIL` → red (critical)
     - `BIOMETRIC_AUTH` → cyan
     - `BIOMETRIC_FAIL` → amber
   - Filter chips at the top: "All" / "Critical" / "Warnings" / "Info".
   - A "Export Audit Log" button that generates a CSV file and shares via `share_plus`.
2. Add a "Security Audit Log" tile in Settings → navigates to this screen.
3. Update all security services (SEC-1 through SEC-5) to log to `SecurityAuditLog` consistently:
   - Every event must include: `eventType` (String), `severity` (enum), `description` (String), `timestamp` (DateTime), `metadata` (String — any extra JSON context, e.g., blocked IP).

---

## PART C — FINAL INTEGRATION & POLISH

---

### INT-1 — Security Paper Compliance Badge

**Goal:** Surface proof of paper compliance directly in the app UI.

**Instructions:**
1. In the Security & Network Overlay panel on Dashboard, replace the simple cipher display with a **Compliance Status Card**:
   ```
   ┌─────────────────────────────────┐
   │  THREE-LAYER SECURITY MODEL     │
   │  Layer 0: ESP32 eFuse    [✓]    │
   │  Layer 1: TLS 1.3        [✓]    │
   │  Layer 2: AES-256-GCM    [✓]    │
   │  Layer 3: Biometric Gate [✓]    │
   │  Replay Guard: Active    [✓]    │
   │  Key Age: 12 min                │
   └─────────────────────────────────┘
   ```
   > Note: "Layer 0: ESP32 eFuse" shows ✓ only in production builds where eFuse has been provisioned. During development with NVS-based keys, this row shows an amber `[DEV]` badge instead of green `[✓]` to clearly distinguish dev from production attestation.
2. Each row reads from live Riverpod state: `deviceAttested`, `tlsVerified`, `biometricAuthTimestamp`, `replayGuardActive`, `sessionKeyAgeMinutes`.
3. Any row showing `[✗]` turns the row text coral/red and adds a pulsing dot.
4. Tapping any row navigates to the `SecurityAuditScreen` (FEAT-9) filtered to that layer's events.

---

### INT-2 — Packages & Build

Add all new packages at once before starting any feature above:

```yaml
dependencies:
  local_auth: ^2.3.0
  fl_chart: ^0.69.0
  multicast_dns: ^0.3.2
  firebase_messaging: ^15.0.0
  firebase_core: ^3.0.0
  pointycastle: ^3.9.1
```

Run after adding:
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Android minimum SDK must be 23+ for `local_auth`. Verify in `android/app/build.gradle`:
```gradle
minSdkVersion 23
```

---

### INT-3 — Final Architecture Checklist

After all features above are complete, verify:

- [ ] `flutter analyze` returns 0 errors, 0 warnings
- [ ] `dart run build_runner build` completes cleanly
- [ ] `flutter build apk --release` succeeds
- [ ] Biometric gate appears on cold start AND after 5-minute background
- [ ] TLS connection uses the CA cert from the live broker — plain TCP connection is refused
- [ ] Pinned CA cert in `assets/certs/broker_ca.crt` matches the broker's certificate (verify with `openssl verify`)
- [ ] Replay guard blocks duplicate nonces in unit test (write one test in `test/security/replay_guard_test.dart`)
- [ ] FHIR JSON export validates against FHIR R4 schema (paste output into https://validator.fhir.org to verify)
- [ ] Security Audit Log has entries after running through a full session
- [ ] All 4 compliance badge rows show ✓ in a live session (Layer 0 shows `[DEV]` amber during development — this is expected)
- [ ] mDNS discovery finds the ESP32 on local network (test on physical device, not emulator — mDNS doesn't work on emulators)
- [ ] Offline buffering stores frames when MQTT is manually disconnected
- [ ] Caregiver push notification arrives on paired device within 10 seconds of threshold breach
- [ ] Consent screen cannot be bypassed — GoRouter redirect enforces it
- [ ] No hardcoded color hex values in any file (grep check: `grep -r "#[0-9A-Fa-f]{6}" lib/ --include="*.dart"`)
- [ ] **eFuse provisioning is NOT done yet** — this is intentional. It happens only after full end-to-end testing across all features is confirmed working.

---

## 📁 NEW FILES AFTER PHASE 2

```
lib/
├── security/
│   ├── tls_config.dart
│   ├── session_key_manager.dart
│   ├── replay_guard.dart
│   ├── device_attestation_service.dart
│   └── exceptions.dart
├── features/
│   ├── auth/
│   │   ├── biometric_service.dart
│   │   ├── biometric_gate_screen.dart
│   │   └── consent_screen.dart
│   ├── analytics/
│   │   ├── hrv_trend_screen.dart
│   │   ├── hrv_analytics_service.dart
│   │   ├── stat_summary_bar.dart
│   │   └── baseline_calibration_service.dart
│   ├── network/
│   │   ├── device_discovery_service.dart
│   │   └── device_discovery_screen.dart
│   ├── caregiver/
│   │   ├── caregiver_service.dart
│   │   └── caregiver_setup_screen.dart
│   ├── export/
│   │   └── fhir_export_service.dart
│   └── security/
│       └── security_audit_screen.dart
├── models/
│   ├── security_audit_log.dart
│   ├── offline_buffer_frame.dart
│   ├── user_baseline.dart
│   ├── consent_record.dart
│   └── connection_quality_log.dart
├── services/
│   ├── offline_buffer_service.dart
│   ├── connection_quality_monitor.dart
│   └── app_lifecycle_observer.dart
assets/
└── certs/
    └── broker_ca.crt        ← CA cert obtained from the live broker server owner
docs/
├── BROKER_TLS_SETUP.md
├── ESP32_FIRMWARE_NOTES.md
├── ESP32_ATTESTATION_SETUP.md   ← covers both NVS (dev) and eFuse (production)
├── ESP32_MDNS_SETUP.md
├── FIREBASE_SETUP.md
└── FHIR_EXPORT_NOTES.md
test/
└── security/
    └── replay_guard_test.dart
```

---

## 📋 EFUSE PROVISIONING — WHEN TO DO IT

This is a standalone reminder outside of the feature order above.

eFuse burning happens **after** this checklist is fully green:
1. All Phase 2 features implemented and `flutter analyze` clean.
2. Full end-to-end session recorded successfully with attestation passing via NVS key.
3. Firmware version locked — no more changes to the HMAC key format or challenge-response protocol.
4. Physical ESP32 device identified that will be used for production/demo.

Only then: follow `docs/ESP32_ATTESTATION_SETUP.md` → Phase 2 (eFuse) section to permanently provision the key. After burning, the compliance badge Layer 0 row changes from `[DEV]` amber to `[✓]` green.

---

*End of Phase 2 prompt. Begin with SEC-1 and work in strict order — security features must be completed before any FEAT-* items. Confirm each item before proceeding to the next.*
