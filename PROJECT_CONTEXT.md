# ECG-SUAS Project Context

> **Last Updated:** April 2026
> **Framework:** Flutter (Android/iOS)
> **State Management:** Riverpod
> **Database:** Isar v3 (on-device NoSQL)
> **Auth:** Firebase Phone Auth (OTP)
> **Biometric Auth:** **REMOVED** — `local_auth` package present in pubspec but not integrated

---

## Table of Contents

1. [App Overview](#1-app-overview)
2. [Tech Stack](#2-tech-stack)
3. [Project Structure](#3-project-structure)
4. [Core Features](#4-core-features)
5. [Architecture & Data Flow](#5-architecture--data-flow)
6. [Key Files](#6-key-files)
7. [Database / Data Models](#7-database--data-models)
8. [APIs & Integrations](#8-apis--integrations)
9. [Environment & Config](#9-environment--config)
10. [Known Issues / TODOs](#10-known-issues--todos)

---

## 1. App Overview

**ECG-SUAS** (Electrocardiogram Secure Unified Acquisition System) is a real-time cardiac telemetry monitoring application that receives ECG data from ESP32 hardware over MQTT, displays live waveforms, performs ML-based arrhythmia detection, and provides emergency alerting.

### Purpose
- Stream secure, low-latency ECG telemetry from ESP32 hardware in real-time (25 Hz)
- Multi-layer security: TLS 1.3, ASCON-128 MAC validation, HMAC-SHA256 device attestation, replay attack prevention
- Detect arrhythmias and critical tachycardia via on-device ML analysis
- HRV (Heart Rate Variability) tracking, baseline calibration, and coherence training
- Offline buffering — frames are queued when disconnected and synced on reconnect
- Export clinical PDF reports and FHIR R4 JSON
- Caregiver peer-to-peer alert forwarding via Firebase Cloud Messaging

### Target Users
- Medical professionals monitoring cardiac patients
- Researchers collecting ECG/HRV data
- Individuals with cardiac conditions requiring continuous monitoring

### Target Platforms
- **Android** (minSdk 21, targetSdk 34)
- **iOS** (12.0+)
- **Web** (PWA-enabled)

---

## 2. Tech Stack

### Framework & Language
| Component | Technology | Version |
|-----------|------------|---------|
| Framework | Flutter | SDK |
| Language | Dart | 3.x |
| Android | minSdk 21, targetSdk 34 | |
| iOS | 12.0+ | |

### State Management
| Package | Purpose |
|---------|---------|
| `flutter_riverpod` ^2.0.0 | Reactive state management with AsyncNotifiers, StateProviders, StreamProviders |
| `go_router` ^13.0.0 | Declarative routing with custom fade/slide page transitions |

### Data & Storage
| Package | Purpose |
|---------|---------|
| `isar` ^3.0.0 | On-device NoSQL database |
| `isar_flutter_libs` ^3.0.0 | Isar native binaries |
| `shared_preferences` ^2.0.0 | Key-value storage for preferences (theme, mock mode, MQTT broker) |

### Networking
| Package | Purpose |
|---------|---------|
| `mqtt_client` ^10.0.0 | MQTT protocol client for ESP32 telemetry |
| `firebase_core` ^4.6.0 | Firebase initialization |
| `firebase_auth` ^6.3.0 | Phone OTP authentication |
| `firebase_messaging` ^16.0.1 | Push notifications (caregiver alerts) |
| `multicast_dns` ^0.3.2 | mDNS ESP32 device discovery on local network |

### Security & Crypto
| Package | Purpose |
|---------|---------|
| `local_auth` ^2.3.0 | Package present but **NOT integrated** — biometric auth was removed |
| `pointycastle` ^3.9.1 | HMAC-SHA256 (device attestation), AES-256-GCM, HKDF key derivation |
| `ascon_cipher.dart` | **Custom pure-Dart ASCON-128** implementation (NIST standard 2023) for MAC tag validation |

### UI & Animations
| Package | Purpose |
|---------|---------|
| `flutter_animate` ^4.0.0 | Declarative animations throughout the app |
| `fl_chart` ^0.69.0 | HRV SDNN/RMSSD trend line charts |
| `google_fonts` ^8.0.2 | Inter font family |
| `smooth_page_indicator` ^1.2.0 | Onboarding worm-style page dots |
| `qr_flutter` ^4.1.0 | QR code generation (sharing) |
| `mobile_scanner` ^5.2.3 | QR code scanning (importing sessions, caregiver pairing) |

### Export & Sharing
| Package | Purpose |
|---------|---------|
| `pdf` ^3.12.0 | Clinical PDF report generation |
| `printing` ^5.13.1 | Print/share PDFs |
| `share_plus` ^10.0.0 | Native OS share sheet |

### Notifications
| Package | Purpose |
|---------|---------|
| `flutter_local_notifications` ^18.0.0 | Local push notifications |
| `home_widget` ^0.7.0 | Android home screen widgets |

### Utilities
| Package | Purpose |
|---------|---------|
| `path_provider` ^2.1.5 | File system paths |
| `url_launcher` ^6.3.0 | Open URLs, phone calls, SMS |
| `sms_autofill` ^2.4.0 | OTP auto-read from SMS |

### Dev Dependencies
| Package | Purpose |
|---------|---------|
| `build_runner` | Code generation |
| `isar_generator` ^3.0.0 | Isar schema generation |
| `flutter_lints` ^3.0.0 | Linting rules |

---

## 3. Project Structure

```
ecg_suas/
├── lib/
│   ├── main.dart                    # App entry: Firebase init, Isar init, GoRouter,
│   │                                  # Riverpod setup, all route definitions,
│   │                                  # _ScaffoldWithBottomNavBar shell,
│   │                                  # AppLifecycleObserver registration
│   │
│   ├── core/
│   │   ├── crypto/
│   │   │   └── ascon_cipher.dart     # Pure-Dart ASCON-128 MAC tag validation
│   │   │                              # (Layer 2 security — authenticates ESP32 payloads)
│   │   │
│   │   ├── models/                   # Core data models
│   │   │   ├── ecg_annotation.dart   # Manual ECG trace annotations (Isar)
│   │   │   ├── ecg_session.dart      # ECG recording session (Isar)
│   │   │   ├── ml_result.dart        # ML arrhythmia detection (plain Dart, not Isar)
│   │   │   ├── seq_gap_event.dart    # MQTT sequence gap tracking (plain Dart)
│   │   │   ├── user.dart             # User profile (Isar)
│   │   │   └── vitals_frame.dart     # Real-time ECG frame: BPM, ADC, seq, nonce (plain Dart)
│   │   │
│   │   ├── providers/
│   │   │   ├── auth_provider.dart     # Firebase Phone Auth — AuthNotifier, AuthState enum
│   │   │   ├── mqtt_provider.dart     # ConnectivityStatusState + ConnectivityStatusBarController
│   │   │   │                              # (latency, cipher suite, TLS verified)
│   │   │   ├── security_provider.dart  # seqGapEvent, seqGapCount, latencyMs, boundDeviceId
│   │   │   └── settings_provider.dart  # ThemeMode, useMockData (default ON), MQTT broker IP/port
│   │   │
│   │   └── services/
│   │       ├── mqtt_service.dart      # MQTT TLS connection, topic subscriptions, JSON parsing,
│   │       │                              # StreamController for vitals (25Hz), ML (~1Hz), status
│   │       ├── mock_data_service.dart  # Synthetic Gaussian PQRST waveform at 25Hz (default ON)
│   │       ├── pdf_service.dart        # Clinical PDF report generation
│   │       └── storage_service.dart     # Isar CRUD — all 13 collections
│   │
│   ├── features/
│   │   ├── alerts/
│   │   │   ├── alert_service.dart       # Vitals stream listener — threshold checking vs
│   │   │   │                              # AlertThresholdModel, baseline calibration
│   │   │   ├── alert_threshold_model.dart  # BPM lower/upper bounds (Isar)
│   │   │   ├── emergency_contact_screen.dart  # SOS contact CRUD
│   │   │   ├── emergency_overlay.dart    # Full-screen SOS red overlay, calls contacts
│   │   │   ├── emergency_sos_controller.dart  # EmergencySosEvent state machine, auto-clear
│   │   │   ├── models/
│   │   │   │   └── emergency_contact.dart  # SOS contact: name, phone, relationship (Isar)
│   │   │   ├── providers/
│   │   │   │   └── emergency_contact_providers.dart  # Emergency contact state providers
│   │   │   └── services/
│   │   │       └── emergency_contact_service.dart  # Emergency contact CRUD
│   │   │
│   │   ├── analytics/
│   │   │   ├── baseline_calibration_service.dart  # Auto-calibrates HRV baseline after 7 sessions
│   │   │   ├── hrv_analytics_service.dart  # Trend data: SDNN/RMSSD averages, best day
│   │   │   ├── hrv_trend_screen.dart   # 7/14/30-day fl_chart line charts + StatSummaryBar
│   │   │   └── stat_summary_bar.dart   # Reusable HRV stats card: avgSDNN, avgRMSSD, trend
│   │   │
│   │   ├── anomaly/
│   │   │   ├── anomaly_replay_screen.dart  # Animate anomaly clip ECG, export to FHIR
│   │   │   ├── models/
│   │   │   │   └── anomaly_clip.dart    # Captured arrhythmia clip: timestamp, type, ECG data (Isar)
│   │   │   └── services/
│   │   │       └── anomaly_capture_service.dart  # 300-frame buffer → 10s clip capture on anomaly
│   │   │
│   │   ├── auth/
│   │   │   ├── consent_screen.dart     # Scroll-to-bottom consent + research opt-in (Isar)
│   │   │   ├── login_screen.dart      # Phone entry (+91) → Firebase OTP
│   │   │   ├── otp_screen.dart        # 6-digit OTP, PinFieldAutoFill, 30s resend
│   │   │   └── register_screen.dart   # Name, age, gender → Firebase profile update
│   │   │
│   │   ├── breathing/
│   │   │   ├── breathing_guide_screen.dart  # 12s cycle: 4s inhale, 1s hold, 6s exhale, 1s hold
│   │   │   │                              # TweenAnimationBuilder color transitions, coherence score
│   │   │   └── models/
│   │   │       └── breathing_session.dart  # Coherence training session record (Isar)
│   │   │
│   │   ├── caregiver/
│   │   │   ├── caregiver_service.dart  # CaregiverPeer with FCM token + pairing code
│   │   │   └── caregiver_setup_screen.dart  # Patient Mode / Caregiver Mode tabs, QR pairing
│   │   │
│   │   ├── export/
│   │   │   ├── fhir_export_service.dart  # FHIR R4 Observation with HR, SDNN, RMSSD components
│   │   │   ├── qr_share_screen.dart   # Share mode (QR display) + Scan mode (import session)
│   │   │   └── qr_share_service.dart  # XOR-obfuscated JSON encode/decode (NOT cryptographic)
│   │   │
│   │   ├── history/
│   │   │   ├── history_detail_screen.dart  # Session detail, stats, ECG sparkline, PDF/FHIR export
│   │   │   ├── history_screen.dart    # Sessions tab + Anomalies tab, swipe-to-delete, flatline empty
│   │   │   └── session_compare_screen.dart  # Side-by-side 2-session BPM + HRV comparison
│   │   │
│   │   ├── monitor/
│   │   │   ├── monitor_screen.dart    # Live dashboard: ECG card, BPM card, Security card
│   │   │   │                              # AppBar header, offline buffering banner
│   │   │   ├── providers/
│   │   │   │   ├── ecg_annotation_providers.dart  # StreamProvider for recent annotations
│   │   │   │   └── ecg_annotation_service.dart    # Add/view manual ECG annotations
│   │   │   └── widgets/
│   │   │       ├── bpm_card.dart           # BPM gauge with odometer, Calm Zone arc, color-coded status
│   │   │       ├── ecg_painter.dart         # CustomPainter: grid, gradient trace, glow, leading dot
│   │   │       ├── live_ecg_card.dart       # 300-sample buffer, 25Hz ticker, annotation markers
│   │   │       └── security_card.dart       # 4-layer security status + connection quality
│   │   │
│   │   ├── network/
│   │   │   ├── device_discovery_screen.dart  # mDNS ESP32 scanner with pairing
│   │   │   └── device_discovery_service.dart  # mDNS lookup, device list management
│   │   │
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart  # 3-page PageView intro with smooth_page_indicator
│   │   │
│   │   ├── reports/
│   │   │   └── reports_screen.dart     # Session list with PDF + FHIR + QR export options
│   │   │
│   │   ├── security/
│   │   │   └── security_audit_screen.dart  # Filterable security log viewer + CSV export
│   │   │
│   │   └── settings/
│   │       └── settings_screen.dart     # Profile, display, MQTT broker, alerts, security, debug SOS
│   │
│   ├── models/                    # Root-level Isar collections
│   │   ├── consent_record.dart       # Consent version + timestamp (Isar)
│   │   ├── connection_quality_log.dart  # Latency, jitter, packet loss, throughput, quality score (Isar)
│   │   ├── device_binding.dart       # ESP32 attestation secrets (Isar)
│   │   ├── offline_buffer_frame.dart # Buffered ECG frames for offline sync (Isar)
│   │   ├── security_audit_log.dart   # Security event log with SecuritySeverity enum (Isar)
│   │   └── user_baseline.dart        # HRV baseline: restingHR, SDNN, RMSSD, isCalibrated (Isar)
│   │
│   ├── providers/
│   │   └── app_state_providers.dart  # App-wide providers:
│   │                                    # TLS/device attestation/replay guard status
│   │                                    # sessionKeyStartedAt, blockedPackets, sequence gaps
│   │                                    # offlineBufferActive, bufferedFramesCount
│   │                                    # attestationDevelopmentMode (default ON)
│   │                                    # securityAuditFilter, backgroundedAt
│   │                                    # consentGiven/onboardingComplete preferences
│   │                                    # ConnectionQualityState class (latency, jitter, packetLoss,
│   │                                    # throughput, qualityScore)
│   │                                    # connectionQualityStateProvider
│   │                                    # replayAttackEventsProvider (stream of REPLAY_BLOCKED)
│   │                                    # deviceAttestationErrorProvider
│   │                                    # sosDebugSimulationProvider (debug only)
│   │
│   ├── security/
│   │   ├── device_attestation_service.dart  # HMAC-SHA256 challenge-response, ESP32 eFuse binding
│   │   ├── exceptions.dart            # CertificateValidationException
│   │   ├── replay_guard.dart          # Nonce queue (1000 entries), ±5s timestamp window
│   │   ├── security_audit_service.dart  # Security event logging to Isar SecurityAuditLog
│   │   ├── session_key_manager.dart    # AES-256-GCM + ASCON-128 key rotation every 30 min
│   │   └── tls_config.dart            # Broker TLS CA certificate loading, SecurityContext setup
│   │
│   ├── services/
│   │   ├── app_lifecycle_observer.dart  # AppLifecycleState tracking, background foreground
│   │   ├── connection_quality_monitor.dart  # Latency/jitter/packet loss tracking, Isar snapshots
│   │   └── offline_buffer_service.dart  # Frame buffering when disconnected, sync on reconnect
│   │
│   ├── shared/theme/
│   │   └── app_theme.dart             # Brand colors, dark/light ThemeData, Inter font via Google Fonts
│   │
│   └── widgets/
│       ├── connectivity_status_bar.dart  # MQTT status bar: RX SECURE/CONNECTING/BUFFERING
│       ├── ecg_sparkline_painter.dart   # Mini ECG for history list items
│       ├── hud_toast.dart              # Head-up display toast notifications (info/warning/error)
│       └── odometer_widget.dart        # Digit-roll BPM animation with overflow fix (ConstrainedBox)
│
├── assets/
│   └── certs/
│       ├── broker_ca.crt              # MQTT broker TLS CA certificate
│       └── README.md
│
├── android/app/
│   ├── google-services.json           # Firebase config
│   └── src/main/AndroidManifest.xml    # Permissions: INTERNET, ACCESS_NETWORK_STATE,
│                                        # USE_BIOMETRIC, USE_FINGERPRINT, CHANGE_WIFI_MULTICAST_STATE
│
├── docs/
│   ├── BROKER_TLS_SETUP.md
│   ├── ESP32_ATTESTATION_SETUP.md
│   ├── ESP32_FIRMWARE_NOTES.md
│   ├── ESP32_MDNS_SETUP.md
│   ├── FHIR_EXPORT_NOTES.md
│   └── FIREBASE_SETUP.md
│
└── server.py                           # Python MQTT broker reference implementation (21KB)
```

---

## 4. Core Features

### 4.1 Live ECG Monitoring
- Real-time waveform display from 300-sample circular buffer at 25 Hz
- `CustomPainter` with gradient trace, glow effects, and animated leading dot
- Grid fade-in animation on load, pulse intensity oscillates with cardiac cycle
- Long-press on trace to add manual annotations (stored in Isar)
- Connection quality overlay: latency, jitter, packet loss, quality score
- Offline buffering banner when MQTT is disconnected

### 4.2 Heart Rate Display
- Animated BPM odometer with digit-roll animation
- `_CalmZoneArcPainter` arc visualization showing heart rate vs personal baseline
- Color-coded status: Normal (green `safe`), Tachycardia (red `alert`), Warning (amber `warning`), Waiting (grey)
- BPM range derived from user baseline (80%-120% of resting HR) or defaults (60-100 BPM)

### 4.3 ML-Based Arrhythmia Detection
- Streams `MLResult` at ~1 Hz from ESP32 device
- Displays arrhythmia type (Normal, PAC Detected, etc.) and confidence
- Captures 10-second ECG clips (250 samples) on non-Normal result
- Stores clips in `AnomalyClip` Isar collection for later review
- 15-second cooldown between captures

### 4.4 Alerting & SOS
- Configurable BPM lower/upper thresholds (default: 40-120 BPM)
- SOS trigger: >180 BPM sustained for 30 consecutive seconds → full-screen red overlay
- Emergency contacts called via `url_launcher`
- Alert throttling: max 1 per 5 seconds
- Baseline-calibrated thresholds using 80%-120% of resting HR (when calibrated)

### 4.5 Session Recording & History
- Records sessions with start/end times, device ID, security compromise flag
- Tracks: avg/min/max BPM, HRV metrics (SDNN, RMSSD, stress index), anomaly count
- Mini sparkline waveform (300 sampled points) in session list
- Side-by-side session comparison (2 sessions, BPM + HRV)
- Swipe-to-delete sessions with `Dismissible`
- Animated flatline empty state when no sessions

### 4.6 HRV Analytics
- SDNN and RMSSD trend charts over 7/14/30 days via `fl_chart`
- Personal baseline tracking (auto-calibrates after 7 recorded sessions)
- Coherence score from RMSSD buffer
- Connection quality overlay on charts
- Statistics summary bar with trend direction indicator

### 4.7 HRV Coherence Training
- 12-second breathing cycle: 4s inhale → 1s hold → 6s exhale → 1s hold
- Animated expanding/contracting circle with smooth color transitions
- Real-time coherence score calculated from RMSSD buffer
- Training sessions recorded to Isar `BreathingSession`

### 4.8 Security Layers
1. **TLS 1.3** — MQTT over SSL with CA certificate validation (`BrokerTlsConfigurator`)
2. **ASCON-128 MAC Tag** — Pure-Dart implementation validates MAC on incoming MQTT payloads (authenticates ESP32)
3. **Device Attestation** — HMAC-SHA256 challenge-response with constant-time comparison
4. **Replay Guard** — Nonce queue (1000 entries), ±5s timestamp window, duplicate detection
5. **Session Key Rotation** — AES-256-GCM + ASCON-128 keys rotated every 30 minutes

### 4.9 Offline Buffering
- When MQTT disconnects, frames are buffered to `OfflineBufferFrame` Isar collection
- `OfflineBufferService` listens to connection state and switches between streaming and buffering
- On reconnect, buffered frames are marked as `synced: true` (sync logic exists, flush to server planned)

### 4.10 Caregiver Network
- Patient Mode: receives alerts and forwards to caregiver FCM tokens
- Caregiver Mode: receives patient alert notifications
- QR code pairing exchange between peers
- FCM token-based peer notifications

### 4.11 Export & Sharing
- Clinical PDF report with session details, statistics, security envelope info
- FHIR R4 JSON Observation with components: heart rate, SDNN, RMSSD, rhythm
- QR code sharing (XOR-obfuscated JSON — **not cryptographic**, for portability only)
- QR code scanning for session import
- Native OS share sheet via `share_plus`

---

## 5. Architecture & Data Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                     FRONTEND (Flutter)                           │
│                                                                   │
│  ┌──────────────┐   ┌────────────────┐   ┌──────────────────┐  │
│  │   Screens   │◄──│  Riverpod      │◄──│  StreamProviders │  │
│  │  (Widgets)   │   │  Providers     │   │  vitals, ml,    │  │
│  └──────────────┘   └────────────────┘   │  annotations    │  │
│        │                   ▲               └──────────────────┘  │
│        │       ┌───────────┘                                    │
│        ▼       ▼                                                │
│  ┌──────────────┐   ┌────────────────┐   ┌──────────────────┐  │
│  │  GoRouter    │   │  Security      │   │  Alert Service   │  │
│  │  (Routes +   │   │  (TLS, Attest, │   │  (Threshold,     │  │
│  │   Redirects)  │   │   Replay, MAC) │   │   SOS, Anomaly)  │  │
│  └──────────────┘   └────────────────┘   └──────────────────┘  │
│                                                                   │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                   ISAR DATABASE                              │ │
│  │  Sessions, Users, AnomalyClips, Baselines, AuditLogs,       │ │
│  │  DeviceBindings, ConsentRecords, BufferFrames, Contacts     │ │
│  └─────────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ MQTT over TLS 1.3 (port 8883)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    ESP32 HARDWARE (Device)                       │
│                                                                   │
│  • ECG ADC (12-bit, 0-4095)                                      │
│  • Gaussian PQRST waveform generation                            │
│  • On-device ML arrhythmia classification                        │
│  • HMAC-SHA256 attestation challenge-response                    │
│  • ASCON-128 MAC tag on each payload                            │
│  • MQTT client (QoS 0 for vitals/ml, QoS 1 for status_relay)   │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Fallback when use_mock_data = true (default)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                  MOCK DATA SERVICE (Dev)                         │
│                                                                   │
│  • Generates synthetic Gaussian PQRST at 25 Hz                  │
│  • BPM drifts 62-88 BPM via sine wave                          │
│  • Simulates ML results (Normal, PAC Detected)                  │
│  • Default ON — app works fully without ESP32                   │
│  • Mock device ID: MOCK_ESP32_ALPHA                             │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

### MQTT Topics

| Topic Pattern | QoS | Direction | Purpose |
|---------------|-----|-----------|---------|
| `ecg/device/+/vitals` | 0 | ESP32 → App | Real-time ECG frames at 25 Hz |
| `ecg/device/+/ml` | 0 | ESP32 → App | ML arrhythmia analysis at ~1 Hz |
| `ecg/device/+/status_relay` | 1 | ESP32 → App | Device status |
| `ecg/challenge/{deviceId}` | 1 | App → ESP32 | Attestation challenge |
| `ecg/attestation/{deviceId}` | 1 | ESP32 → App | Attestation response |

### Routing Flow (GoRouter)

```
App Launch
    │
    ▼
/splash (2.8s animated)
    │
    ├──► Redirect: consent_given? → /consent : continue
    │
    ▼
Check AuthState
    │
    ├──► unknown → stay on /splash
    ├──► unauthenticated → /login
    ├──► authenticated + !onboarding_complete → /onboarding
    └──► authenticated + onboarding_complete → /monitor
```

### Key Providers
- `mqttServiceProvider` — `AsyncNotifier<MqttConnectionState>` managing TLS MQTT lifecycle
- `vitalsStreamProvider` — `StreamProvider<VitalsFrame>` auto-switches mock/live
- `mlStreamProvider` — `StreamProvider<MLResult>` auto-switches mock/live
- `sessionsListProvider` — `FutureProvider<List<EcgSession>>` (no autoDispose to prevent crash)
- `anomalyClipsListProvider` — `FutureProvider<List<AnomalyClip>>` (no autoDispose)
- `connectionQualityStateProvider` — `Provider<ConnectionQualityState>`
- `mqttStatusProvider` — `NotifierProvider<ConnectivityStatusBarController, ConnectivityStatusState>`
- `tlsVerifiedProvider`, `deviceAttestedProvider`, `replayGuardActiveProvider` — `StateProvider<bool>`
- `sosDebugSimulationProvider` — `StateProvider<bool>` for debug SOS testing
- `attestationDevelopmentModeProvider` — `StateProvider<bool>` (default `true`)

---

## 6. Key Files

### Entry Point
| File | Description |
|------|-------------|
| `lib/main.dart` | Firebase init, Isar open (13 schemas), Riverpod `ProviderScope`, GoRouter with 17 routes, `RouterNotifier` for auth redirects, `_rootNavigatorKey` wrapped in `Provider<GlobalKey<NavigatorState>>` (fixes theme crash), `AppLifecycleObserver` registration, `_ScaffoldWithBottomNavBar` shell with `AnimatedSwitcher` transitions, `_buildFadeSlideTransition` for all pages |

### Authentication
| File | Description |
|------|-------------|
| `lib/core/providers/auth_provider.dart` | `AuthNotifier` managing Firebase Phone Auth. `AuthStatus` enum: `unknown`, `unauthenticated`, `awaitingOtp`, `authenticated`. OTP send/verify with `debugPrint` for troubleshooting. |
| `lib/features/auth/otp_screen.dart` | `PinFieldAutoFill` from `sms_autofill`. Auto-submits on 6-digit entry. `Icons.sms` icon (emoji removed). 30s resend countdown. |
| `lib/features/auth/login_screen.dart` | Phone input with `+91` prefix. Firebase `verifyPhoneNumber` → navigates to OtpScreen. |
| `lib/features/auth/register_screen.dart` | Post-auth profile completion: name, age, gender. Updates Firebase user profile. |
| `lib/features/auth/consent_screen.dart` | Scroll-to-bottom gate. Research opt-in checkbox. `ConsentRecord` persisted to Isar. Read-only mode for Settings. |

### MQTT & Data
| File | Description |
|------|-------------|
| `lib/core/services/mqtt_service.dart` | `MQTTService` AsyncNotifier. TLS connection with `BrokerTlsConfigurator`. Exponential backoff reconnection (1s→2s→4s→...→30s). Topic subscriptions. JSON parsing. Passes payloads through `ReplayGuard`, then pushes to `StreamController`s. Exports `mqttServiceProvider`, `vitalsStreamProvider`, `mlStreamProvider`, `mlStreamProvider`. |
| `lib/core/services/mock_data_service.dart` | `MockDataService` generating Gaussian PQRST waveform at 25 Hz. BPM drifts 62-88 BPM via sine wave. Mock ML stream at ~1 Hz alternating Normal/PAC. Mock device ID: `MOCK_ESP32_ALPHA`. |
| `lib/core/services/storage_service.dart` | Isar CRUD wrapper for all 13 collections. `sessionsListProvider` and `anomalyClipsListProvider` without `autoDispose` (prevents `_dependents.isEmpty` crash). `deleteSession(id)` method for swipe-to-delete. |

### Security
| File | Description |
|------|-------------|
| `lib/security/tls_config.dart` | `BrokerTlsConfigurator` loads `assets/certs/broker_ca.crt`, configures `SecurityContext`, sets `onBadCertificate` to always reject bad certs |
| `lib/core/crypto/ascon_cipher.dart` | Pure-Dart ASCON-128 implementation. Validates MAC tag on incoming MQTT payloads (Layer 2 — authenticates ESP32). Uses constant-time comparison to prevent timing attacks |
| `lib/security/device_attestation_service.dart` | HMAC-SHA256 challenge-response. Sends challenge on `ecg/challenge/{deviceId}`, expects response on `ecg/attestation/{deviceId}` within 3s. `DeviceBinding` persistence. Constant-time signature comparison via PointyCastle |
| `lib/security/replay_guard.dart` | `ReplayGuard` class. Maintains queue of last 1000 nonces. Validates timestamp within ±5s window. Tracks blocked packets. Exposes `validate()` returning `Future<bool>` |
| `lib/security/session_key_manager.dart` | `SessionKeyManager` generates AES-256-GCM + ASCON-128 keys. `start()` schedules 30-minute rotation. `rotateKey()` derives new key via HKDF from device secret |
| `lib/security/security_audit_service.dart` | Logs security events to Isar `SecurityAuditLog`. `SecuritySeverity` enum: `info`, `warn`, `critical` |
| `lib/security/exceptions.dart` | `CertificateValidationException` |

### Connection Quality & Offline
| File | Description |
|------|-------------|
| `lib/core/providers/mqtt_provider.dart` | `ConnectivityStatusState` class (connectionState, latencyMs, activeCipher, brokerIp, brokerPort, tlsVerified). `ConnectivityStatusBarController` Notifier aggregates from other providers. `mqttStatusProvider` |
| `lib/services/connection_quality_monitor.dart` | Monitors latency (via MQTT ping), jitter, packet loss. Calculates composite quality score (0-100). Persists `ConnectionQualityLog` to Isar every 60 seconds |
| `lib/services/offline_buffer_service.dart` | Listens to `mqttStatusProvider`. Buffers `VitalsFrame` to `OfflineBufferFrame` Isar collection when disconnected. Switches to streaming when reconnecting |

### Monitoring UI
| File | Description |
|------|-------------|
| `lib/features/monitor/monitor_screen.dart` | `SafeArea` → `Column` → `AnimatedSize` offline banner → `Expanded(flex:2)` ECG card → `SizedBox(16)` → `IntrinsicHeight` Row with BPM + Security cards. Scanline overlay. `AnimatedSwitcher` page transitions |
| `lib/features/monitor/widgets/live_ecg_card.dart` | 300-sample circular buffer. `SingleTickerProviderStateMixin` ticker advances at exactly 25 Hz (elapsed-time delta). `EcgPainter` with `gridOpacity` fade-in and `pulseIntensity` oscillation. Entry animation: `.animate().fadeIn().scaleXY()` (applied inside build, NOT on Expanded — prevents zero-height collapse). Long-press for annotation |
| `lib/features/monitor/widgets/ecg_painter.dart` | `EcgPainter` CustomPainter. Draws grid (minor/major lines), gradient trace (backwards from currentIndex), leading dot with `MaskFilter.blur`, annotation markers. Parameters: `gridOpacity`, `pulseIntensity`, `enableGlow` |
| `lib/features/monitor/widgets/bpm_card.dart` | `BpmCard` ConsumerWidget. `_CalmZoneArcPainter` arc gauge. `OdometerWidget` digit-roll BPM. `TweenAnimationBuilder<Color?>` for smooth color transitions. `AnimatedContainer` pulse. Entry animation inside build method |
| `lib/features/monitor/widgets/security_card.dart` | `SecurityCard` ConsumerWidget. Shows 4 layers: ESP32 eFuse, TLS 1.3, AES-256-GCM, Replay Guard. Connection quality badge. `LayoutBuilder` + `SingleChildScrollView` to prevent overflow. Entry animation inside build method |

### Alerts
| File | Description |
|------|-------------|
| `lib/features/alerts/alert_service.dart` | `AlertService` watches vitals stream. Checks BPM vs `AlertThresholdModel` with baseline calibration. SOS: >180 BPM for 30s → `EmergencySosEvent`. Throttles to 1 alert per 5s |
| `lib/features/alerts/emergency_sos_controller.dart` | `EmergencySosEvent` data class. `EmergencySosController` AutoDisposeNotifier with auto-clear timer. `trigger()` / `clear()` |
| `lib/features/alerts/emergency_overlay.dart` | Full-screen red `Material` overlay. Shows BPM, countdown to SMS, call/dismiss buttons. BPM must drop below threshold to dismiss |

### History & Sessions
| File | Description |
|------|-------------|
| `lib/features/history/history_screen.dart` | `TabBarView`: Sessions tab + Anomalies tab. `sessionsListProvider` without `autoDispose`. `anomalyClipsListProvider` without `autoDispose`. `Dismissible` swipe-to-delete. `_FlatlineEcgPainter` animated empty state |
| `lib/features/history/history_detail_screen.dart` | Session stats, sparkline, PDF/FHIR/QR export buttons, HRV metrics display |
| `lib/features/history/session_compare_screen.dart` | Side-by-side comparison of 2 sessions with ECG painters |

### Analytics & HRV
| File | Description |
|------|-------------|
| `lib/features/analytics/hrv_trend_screen.dart` | `SegmentedButton` for 7/14/30 day windows. `_LineCard` fl_chart line charts for SDNN and RMSSD. `StatSummaryBar`. `baselineCalibrationServiceProvider` |
| `lib/features/analytics/baseline_calibration_service.dart` | Auto-calibrates after 7 sessions. Computes median restingHR, SDNN, RMSSD. Stores `UserBaseline` with calibration dates |
| `lib/features/analytics/hrv_analytics_service.dart` | `HrvTrendData` class. `loadTrendData()` fetches sessions in date range, computes averages and best day |

### HRV Breathing
| File | Description |
|------|-------------|
| `lib/features/breathing/breathing_guide_screen.dart` | `SingleTickerProviderStateMixin` for 12s cycle animation. 4 phases: inhale, holdOut, exhale, holdIn. `TweenAnimationBuilder<Color?>` for smooth phase color transitions. RMSSD-based coherence score. Records `BreathingSession` on completion |

### Export
| File | Description |
|------|-------------|
| `lib/core/services/pdf_service.dart` | `PdfExportService` generates clinical PDF with session data, stats, security envelope |
| `lib/features/export/fhir_export_service.dart` | `FhirExportService` generates FHIR R4 Observation with components: heart rate (LOINC 8867-4), SDNN, RMSSD, rhythm |
| `lib/features/export/qr_share_service.dart` | XOR-obfuscated JSON encode/decode. `encodeSession()` and `decodeSession()`. **WARNING**: Not cryptographic — XOR is trivially reversible. For portability only |
| `lib/features/export/qr_share_screen.dart` | Two modes: `share` (displays QR via `qr_flutter`) and `scan` (imports session via `mobile_scanner`) |

### Settings & Configuration
| File | Description |
|------|-------------|
| `lib/features/settings/settings_screen.dart` | Sections: User Profile, Display (theme toggle), MQTT Broker (IP + port), Mock Data toggle, Alerts (thresholds, contacts), Security (audit log, attestation dev mode), Debug SOS simulation, About, Consent. IP field uses `TextInputType.url` keyboard |

### Anomaly
| File | Description |
|------|-------------|
| `lib/features/anomaly/anomaly_replay_screen.dart` | `AnimationController` replays anomaly clip ECG. ECG painter + BPM display. FHIR export button |
| `lib/features/anomaly/services/anomaly_capture_service.dart` | Maintains 300-frame buffer. On non-Normal ML result (15s cooldown), captures 250-sample clip |

### Caregiver & Network
| File | Description |
|------|-------------|
| `lib/features/caregiver/caregiver_service.dart` | `CaregiverPeer` with FCM token and pairing code. Peer notification forwarding via Firebase Messaging |
| `lib/features/caregiver/caregiver_setup_screen.dart` | Tabbed: Patient Mode / Caregiver Mode. QR pairing display/scanning. Peer list management |
| `lib/features/network/device_discovery_screen.dart` | mDNS `_ecg._tcp.local` ESP32 scanner. Device list with IP display and pairing button |
| `lib/features/network/device_discovery_service.dart` | `multicast_dns` lookup, device list management |

### Security Audit
| File | Description |
|------|-------------|
| `lib/features/security/security_audit_screen.dart` | `SecurityAuditLog` viewer. Filterable by event type (KEY_ROTATION, TLS_VERIFIED, ATTESTATION_PASS, REPLAY_BLOCKED, etc.) and severity. CSV export. `AnimatedList` for live updates |

### App Lifecycle
| File | Description |
|------|-------------|
| `lib/services/app_lifecycle_observer.dart` | `WidgetsBindingObserver` tracks `AppLifecycleState`. Records `backgroundedAt` timestamp. Used for session cleanup and offline detection |

### Providers
| File | Description |
|------|-------------|
| `lib/providers/app_state_providers.dart` | Core state: TLS/device attestation/replay guard status, session key age, blocked packets, sequence gaps, offline buffering state, attestation dev mode, debug SOS simulation, backgrounded timestamp, consent/onboarding prefs, `ConnectionQualityState`, `connectionQualityStateProvider`, `replayAttackEventsProvider`, `deviceAttestationErrorProvider` |
| `lib/core/providers/settings_provider.dart` | Theme (default dark), mock data toggle (default ON), MQTT broker IP (default `10.0.2.15`), port (default 8883) |

### Shared Widgets
| File | Description |
|------|-------------|
| `lib/widgets/connectivity_status_bar.dart` | MQTT status display: "RX SECURE" (green) / "BUFFERING" (amber) / "CONNECTING" (grey). Pulsing animation when reconnecting. Taps to open device discovery |
| `lib/widgets/odometer_widget.dart` | Digit-roll BPM animation. Fixed 3-digit display. `ConstrainedBox(maxWidth: 66)` + `ClipRect` + `overflow: TextOverflow.clip` prevents overflow during tween animation |
| `lib/widgets/ecg_sparkline_painter.dart` | Mini ECG waveform for `ListTile` items in history |
| `lib/widgets/hud_toast.dart` | Head-up display toast: `HudToastType.info/warning/error`. `OverlayEntry`-based display |

### Theme
| File | Description |
|------|-------------|
| `lib/shared/theme/app_theme.dart` | Brand colors: `primary` #00D4FF, `secondary` #0066FF, `alert` #FF3B5C, `warning` #FFB800, `safe` #00D68F. Dark theme: scaffold #080C18, card #0D1A2A. Light theme: scaffold #F5F7FA, card white, clinical primary #0A2463. Google Fonts Inter throughout. Card elevation: 0 (dark), 1 (light) |

---

## 7. Database / Data Models

All Isar collections registered in `main.dart` (13 total):

### Registered Isar Collections
| Schema | File | Purpose |
|--------|------|---------|
| `EcgSessionSchema` | `lib/core/models/ecg_session.dart` | ECG recording sessions |
| `UserSchema` | `lib/core/models/user.dart` | User profile with phone index |
| `AlertThresholdModelSchema` | `lib/features/alerts/alert_threshold_model.dart` | BPM alert thresholds |
| `AnomalyClipSchema` | `lib/features/anomaly/models/anomaly_clip.dart` | Captured arrhythmia clips |
| `BreathingSessionSchema` | `lib/features/breathing/models/breathing_session.dart` | Coherence training records |
| `EcgAnnotationSchema` | `lib/core/models/ecg_annotation.dart` | Manual ECG trace annotations |
| `EmergencyContactSchema` | `lib/features/alerts/models/emergency_contact.dart` | SOS contact list |
| `SecurityAuditLogSchema` | `lib/models/security_audit_log.dart` | Security event log |
| `ConnectionQualityLogSchema` | `lib/models/connection_quality_log.dart` | Network quality metrics |
| `OfflineBufferFrameSchema` | `lib/models/offline_buffer_frame.dart` | Offline ECG buffer frames |
| `UserBaselineSchema` | `lib/models/user_baseline.dart` | HRV baseline calibration |
| `ConsentRecordSchema` | `lib/models/consent_record.dart` | Consent version tracking |
| `DeviceBindingSchema` | `lib/models/device_binding.dart` | ESP32 attestation secrets |

### Non-Persisted Runtime Models (core/models/)
| Model | Purpose |
|-------|---------|
| `VitalsFrame` | Real-time ECG frame: deviceId, rawValue (ADC 0-4095), bpm, leadsOff, seq, seqGap, serverTs, nonce, timestampMs, receivedAt |
| `MLResult` | ML analysis: deviceId, seq, arrhythmia, confidence, stressIndex, sdnn, rmssd, noiseFlag, mlLatencyMs, nonce, timestampMs |
| `SeqGapEvent` | MQTT sequence gap: deviceId, gapSize, lastSeq, currentSeq, detectedAt |

### Key Schemas

**EcgSession**
```dart
@collection
class EcgSession {
  Id id = Isar.autoIncrement;
  @Index() DateTime startTime;
  DateTime? endTime;
  String deviceId;
  int totalAnomalies;
  double avgBpm, minBpm, maxBpm;
  double avgStressIndex, avgSdnn, avgRmssd;
  double averageConnectionQualityScore;
  String dominantArrhythmia;
  String? clinicalNotes;
  bool securityCompromised;
  int framesProcessed;
  List<double> trendlineData; // 300 sampled points
}
```

**SecurityAuditLog** (with `SecuritySeverity` enum)
```dart
@collection
class SecurityAuditLog {
  Id id = Isar.autoIncrement;
  @Index() DateTime timestamp;
  @Index() String eventType;  // KEY_ROTATION, TLS_VERIFIED, ATTESTATION_PASS,
                                // ATTESTATION_FAIL, REPLAY_BLOCKED, SEQ_GAP, etc.
  String severity;              // info, warn, critical
  String description;
  String? metadata;             // JSON string
}
```

**UserBaseline**
```dart
@collection
class UserBaseline {
  Id id = Isar.autoIncrement;
  double restingHR, sdnnBaseline, rmssdBaseline;
  DateTime? calibrationStartDate, calibrationEndDate;
  bool isCalibrated;
  int sessionCount;            // Must reach 7 for calibration
}
```

**AnomalyClip**
```dart
@collection
class AnomalyClip {
  Id id = Isar.autoIncrement;
  @Index() DateTime timestamp;
  late String anomalyType;     // e.g. "PAC Detected"
  late int peakBpm;
  late List<double> ecgData;  // 10s = 250 samples at 25 Hz
}
```

**DeviceBinding**
```dart
@collection
class DeviceBinding {
  Id id = Isar.autoIncrement;
  @Index(unique: true) String deviceId;
  String attestationSecretBase64;
  String? displayName;
  bool isProductionEfuseProvisioned;
  DateTime? lastAttestedAt;
}
```

---

## 8. APIs & Integrations

### Firebase

**Project:** `ecg-suas`
**Storage Bucket:** `ecg-suas.firebasestorage.app`

| Service | Usage |
|---------|-------|
| **Firebase Auth** | Phone OTP. `verifyPhoneNumber` sends SMS, `signInWithCredential` verifies. User profile stored in Isar `User` collection |
| **Firebase Messaging** | Caregiver peer-to-peer alert forwarding. `firebase_messaging` configured but not used for in-app push notifications |

### MQTT Broker

| Parameter | Default | Purpose |
|-----------|---------|---------|
| Protocol | MQTT over TLS 1.3 | Encrypted telemetry transport |
| Default IP | `10.0.2.15` | Android emulator → host localhost |
| Default Port | `8883` | TLS port |
| Client ID | `flutter_ecg_XXXXXX` | Random 6-char suffix |
| Keep Alive | 60s | Connection heartbeat |
| Reconnection | Exponential backoff (1s→2s→4s→...→30s max) | Auto-reconnect |

### External Libraries

| Library | Purpose |
|---------|---------|
| **Google Fonts (Inter)** | Typography throughout both themes |
| **smooth_page_indicator** | Onboarding worm-style page indicator |
| **fl_chart** | HRV SDNN/RMSSD line charts |
| **qr_flutter / mobile_scanner** | Session QR sharing and import |
| **pdf / printing** | Clinical PDF report generation and print/share |
| **share_plus** | Native OS share sheet |
| **url_launcher** | Phone calls, SMS, external URLs |
| **pointycastle** | HMAC-SHA256, AES-256-GCM, HKDF |
| **sms_autofill** | OTP auto-read from SMS |

---

## 9. Environment & Config

### Required Setup Steps

#### 1. Firebase Configuration
```bash
# Place google-services.json in android/app/
# File is present: android/app/google-services.json
```

#### 2. MQTT Broker
```bash
# Default (no config needed for emulator):
MQTT Broker IP: 10.0.2.15   # Android emulator → host localhost
MQTT Broker Port: 8883      # TLS

# For physical device: Settings → MQTT Broker (IP + port)
```

#### 3. ESP32 Device
```bash
# Certificate setup:
assets/certs/broker_ca.crt   # MQTT broker CA for TLS validation

# Configure ESP32 with:
# - MQTT broker address
# - TLS CA certificate
# - Device attestation secret
# - HMAC-SHA256 key for attestation
```

### SharedPreferences Keys

| Key | Type | Default | Purpose |
|-----|------|---------|---------|
| `is_dark_mode` | bool | `true` | Theme mode |
| `use_mock_data` | bool | `true` | **Mock vs live MQTT — default ON for dev** |
| `mqtt_broker_ip` | String | `10.0.2.15` | Broker address |
| `mqtt_broker_port` | int | `8883` | Broker TLS port |
| `consent_given` | bool | `false` | Consent gate |
| `onboarding_complete` | bool | `false` | Onboarding flow |

### Build Targets
```gradle
minSdkVersion: 21
targetSdkVersion: 34
compileSdkVersion: 34
```

### Server Reference
`server.py` at project root is a Python MQTT broker reference implementation (~22KB) for local development and testing.

---

## 10. Known Issues / TODOs

### Active Known Issues

1. **Biometric Authentication Removed**
   The `local_auth` package remains in `pubspec.yaml` but is **completely unused**. All biometric code was removed in a prior session. `AndroidManifest.xml` still declares `USE_BIOMETRIC` and `USE_FINGERPRINT` permissions (not harmful but should be removed for clean production builds).

2. **Mock Data Default ON**
   `useMockDataProvider` defaults to `true` in `settings_provider.dart`. This is intentional for development — the app works fully without an ESP32 broker. Set to `false` in production.

3. **Attestation Development Mode Default ON**
   `attestationDevelopmentModeProvider` defaults to `true`. This bypasses hardware eFuse checks during development. Set to `false` in production with a properly provisioned ESP32.

4. **QR Code Sharing is NOT Cryptographic**
   `QrShareService` uses XOR obfuscation (`_obfuscate()`) which is trivially reversible. Session data shared via QR should not be considered private. A proper encrypted QR export using the session key would be needed for sensitive data.

### Unfinished Features

1. **Caregiver Network** — UI and pairing flow exist but backend FCM forwarding logic is incomplete
2. **Offline Buffer Sync** — Frames are buffered to Isar when offline but the flush-to-server logic on reconnect is not implemented
3. **Push Notifications** — Firebase Messaging is configured but not actively used for alert forwarding to the user's own device
4. **FHIR Export** — `FhirExportService` generates valid FHIR R4 Observation JSON but full Bundle/Patient resource linkage is not implemented

### Debug Features (Development Only)

1. **Debug SOS Simulation** — `sosDebugSimulationProvider` in settings toggles artificial >180 BPM event for testing the SOS overlay without real hardware
2. **Firebase Auth Debug Logging** — `auth_provider.dart` contains `debugPrint` statements for troubleshooting OTP issues. Remove before production
3. **ASCON-128 Development Note** — The ASCON cipher is a production-grade NIST standard implementation but is currently only used for MAC tag validation of incoming MQTT payloads. Full authenticated encryption (encrypt-then-MAC) is the intended final state

### Production Deployment Checklist

- [ ] Set `useMockDataProvider` to `false`
- [ ] Set `attestationDevelopmentModeProvider` to `false`
- [ ] Remove `debugPrint` statements in `auth_provider.dart`
- [ ] Configure real MQTT broker IP in settings
- [ ] Ensure ESP32 has valid TLS CA cert for broker
- [ ] Test Firebase OTP flow with real phone numbers
- [ ] Remove `USE_BIOMETRIC` / `USE_FINGERPRINT` from `AndroidManifest.xml`
- [ ] Verify Isar migrations if schema changes are made
- [ ] Review `AnalysisOptions` for `info`-level warnings before release
- [ ] Replace XOR-based QR obfuscation with session-key encryption if privacy is required
