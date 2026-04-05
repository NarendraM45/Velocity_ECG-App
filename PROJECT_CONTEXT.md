# ECG-SUAS Project Context

> **Last Updated:** April 2026  
> **Framework:** Flutter (Android/iOS/Web)  
> **State Management:** Riverpod  
> **Database:** Isar (on-device NoSQL)  
> **Auth:** Firebase Phone Auth (OTP)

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
- Stream secure, low-latency ECG telemetry from ESP32 hardware in real-time
- Detect arrhythmias and critical tachycardia via on-device ML analysis
- Provide HRV (Heart Rate Variability) tracking and coherence training
- Export clinical PDF reports and FHIR-compliant data
- Multi-layer security: TLS 1.3, device attestation, replay attack prevention

### Target Users
- Medical professionals monitoring cardiac patients
- Researchers collecting ECG/HRV data
- Individuals with cardiac conditions requiring continuous monitoring

---

## 2. Tech Stack

### Framework & Language
| Component | Technology | Version |
|-----------|------------|---------|
| Framework | Flutter | SDK |
| Language | Dart | 3.x |
| Platform | Android | minSdk 21, targetSdk 34 |
| Platform | iOS | 12.0+ |
| Platform | Web | PWA-enabled |

### State Management
| Package | Purpose |
|---------|---------|
| `flutter_riverpod` ^2.0.0 | Reactive state management with providers |
| `go_router` ^13.0.0 | Declarative routing with redirect guards |

### Data & Storage
| Package | Purpose |
|---------|---------|
| `isar` ^3.0.0 | On-device NoSQL database |
| `shared_preferences` ^2.0.0 | Key-value storage for preferences |

### Networking
| Package | Purpose |
|---------|---------|
| `mqtt_client` ^10.0.0 | MQTT protocol client for ESP32 communication |
| `firebase_core` ^4.6.0 | Firebase initialization |
| `firebase_auth` ^6.3.0 | Phone OTP authentication |
| `firebase_messaging` ^16.0.1 | Push notifications |

### UI & Animations
| Package | Purpose |
|---------|---------|
| `flutter_animate` ^4.0.0 | Declarative animations |
| `fl_chart` ^0.69.0 | Line charts for HRV trends |
| `google_fonts` ^8.0.2 | Inter font family |
| `smooth_page_indicator` ^1.2.0 | Onboarding page dots |
| `qr_flutter` ^4.1.0 | QR code generation |
| `mobile_scanner` ^5.2.3 | QR code scanning |

### Security & Crypto
| Package | Purpose |
|---------|---------|
| `local_auth` ^2.3.0 | Biometric authentication (DISABLED) |
| `pointycastle` ^3.9.1 | Cryptographic operations |
| `home_widget` ^0.7.0 | Android widgets |

### Export & Sharing
| Package | Purpose |
|---------|---------|
| `pdf` ^3.12.0 | PDF generation |
| `printing` ^5.13.1 | Print/share PDFs |
| `share_plus` ^10.0.0 | Native share dialogs |
| `sms_autofill` ^2.4.0 | OTP auto-read from SMS |

### Utilities
| Package | Purpose |
|---------|---------|
| `path_provider` ^2.1.5 | File system paths |
| `url_launcher` ^6.3.0 | Open URLs/external apps |
| `multicast_dns` ^0.3.2 | mDNS for device discovery |
| `flutter_local_notifications` ^18.0.0 | Local push notifications |

### Dev Dependencies
| Package | Purpose |
|---------|---------|
| `build_runner` | Code generation |
| `isar_generator` | Isar schema generation |
| `flutter_lints` | Linting rules |

---

## 3. Project Structure

```
ecg_suas/
├── lib/
│   ├── main.dart                    # App entry, Isar init, Firebase init, GoRouter setup
│   │
│   ├── core/
│   │   ├── models/                 # Core data models
│   │   │   ├── ecg_session.dart    # ECG recording session
│   │   │   ├── vitals_frame.dart   # Real-time vitals (BPM, raw ADC)
│   │   │   ├── ml_result.dart      # ML arrhythmia detection results
│   │   │   ├── seq_gap_event.dart  # MQTT sequence gap tracking
│   │   │   └── user.dart           # User profile
│   │   │
│   │   ├── providers/              # Core Riverpod providers
│   │   │   ├── auth_provider.dart  # Firebase Phone Auth state
│   │   │   ├── settings_provider.dart  # Theme, mock mode, MQTT broker
│   │   │   └── security_provider.dart  # Seq gap, latency, bound device
│   │   │
│   │   └── services/               # Core services
│   │       ├── mqtt_service.dart   # MQTT connection, TLS, reconnection
│   │       ├── mock_data_service.dart  # Synthetic ECG generation (25Hz)
│   │       ├── storage_service.dart    # Isar CRUD operations
│   │       └── pdf_service.dart        # Clinical PDF report generation
│   │
│   ├── features/
│   │   ├── auth/                   # Authentication flow
│   │   │   ├── consent_screen.dart    # Informed consent (scroll-to-bottom)
│   │   │   ├── login_screen.dart      # Phone entry → OTP
│   │   │   ├── otp_screen.dart        # 6-digit OTP with SMS auto-fill
│   │   │   └── register_screen.dart   # Profile completion (name, age, gender)
│   │   │
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart  # 3-page intro with PageView
│   │   │
│   │   ├── monitor/                # Live ECG monitoring
│   │   │   ├── monitor_screen.dart     # Main dashboard with cards
│   │   │   ├── widgets/
│   │   │   │   ├── live_ecg_card.dart    # Real-time ECG waveform (CustomPainter)
│   │   │   │   ├── ecg_painter.dart       # ECG trace rendering (glow, gradient)
│   │   │   │   ├── bpm_card.dart          # Heart rate with odometer animation
│   │   │   │   ├── security_card.dart     # Security layer status display
│   │   │   │   └── connectivity_status_bar.dart  # MQTT status bar
│   │   │   ├── providers/
│   │   │   │   └── ecg_annotation_providers.dart  # Annotation stream
│   │   │   └── services/
│   │   │       └── ecg_annotation_service.dart    # Add/view ECG annotations
│   │   │
│   │   ├── history/                # Session history
│   │   │   ├── history_screen.dart       # List sessions + anomaly clips
│   │   │   └── history_detail_screen.dart # Session detail with stats
│   │   │
│   │   ├── reports/                # Analytics & export
│   │   │   └── reports_screen.dart  # Session list + export (PDF/FHIR)
│   │   │
│   │   ├── analytics/              # HRV analytics
│   │   │   ├── hrv_trend_screen.dart    # SDNN/RMSSD line charts
│   │   │   ├── hrv_analytics_service.dart  # Trend data calculation
│   │   │   └── stat_summary_bar.dart     # HRV stats summary
│   │   │
│   │   ├── alerts/                 # Alerting
│   │   │   ├── alert_service.dart      # Threshold monitoring, SOS detection
│   │   │   ├── anomaly_capture_service.dart  # Capture 10s clips on anomaly
│   │   │   ├── emergency_sos_overlay.dart    # Full-screen emergency overlay
│   │   │   ├── emergency_sos_controller.dart  # SOS state machine
│   │   │   └── threshold_settings_screen.dart  # BPM threshold config
│   │   │
│   │   ├── settings/               # Configuration
│   │   │   └── settings_screen.dart  # All app settings in sections
│   │   │
│   │   ├── breathing/              # HRV coherence training
│   │   │   └── breathing_guide_screen.dart  # 12s breath cycle with animation
│   │   │
│   │   ├── export/                 # Data export
│   │   │   ├── fhir_export_service.dart  # FHIR R4 export (planned)
│   │   │   └── qr_share_service.dart    # QR code session sharing
│   │   │
│   │   └── caregiver/              # Caregiver network
│   │       ├── caregiver_service.dart   # Caregiver device management
│   │       ├── caregiver_setup_screen.dart
│   │       └── device_discovery_screen.dart  # mDNS ESP32 discovery
│   │
│   ├── security/                   # Security infrastructure
│   │   ├── device_attestation_service.dart  # HMAC-SHA256 challenge-response
│   │   ├── replay_guard.dart            # Nonce validation, replay prevention
│   │   ├── session_key_manager.dart     # AES-256-GCM key management
│   │   ├── security_audit_service.dart # Security event logging
│   │   └── security_audit_screen.dart  # Security log viewer
│   │
│   ├── providers/                  # App-wide state providers
│   │   └── app_state_providers.dart  # Connection quality, TLS status, preferences
│   │
│   ├── widgets/                   # Shared widgets
│   │   ├── hud_toast.dart             # Head-up display toast notifications
│   │   ├── ecg_sparkline_painter.dart # Mini ECG waveform for history list
│   │   ├── odometer_widget.dart       # Digit roll animation for BPM
│   │   └── connectivity_status_bar.dart  # Re-export from monitor
│   │
│   ├── models/                    # Root-level models (Isar collections)
│   │   ├── security_audit_log.dart    # Security event records
│   │   ├── connection_quality_log.dart # Network metrics log
│   │   ├── user_baseline.dart         # HRV baseline calibration
│   │   ├── offline_buffer_frame.dart   # Offline telemetry buffer
│   │   ├── device_binding.dart        # Attestation secrets
│   │   ├── consent_record.dart        # Consent with version tracking
│   │   ├── alert_threshold_model.dart  # BPM alert thresholds
│   │   ├── emergency_contact.dart      # SOS contact list
│   │   ├── anomaly_clip.dart          # Captured anomaly data
│   │   ├── breathing_session.dart     # Coherence training records
│   │   └── ecg_annotation.dart        # Manual trace annotations
│   │
│   ├── services/                   # Root-level services
│   │   ├── app_lifecycle_observer.dart  # App lifecycle tracking
│   │   └── hive_migration.dart         # Future migration (stub)
│   │
│   └── shared/theme/
│       └── app_theme.dart          # Colors, typography, dark/light themes
│
├── assets/
│   └── certs/
│       └── broker_ca.crt           # MQTT broker TLS CA certificate
│
├── android/app/
│   ├── google-services.json        # Firebase configuration
│   └── src/main/AndroidManifest.xml  # Permissions: INTERNET, BIOMETRIC, etc.
│
├── ios/Runner/
│   └── Info.plist                 # iOS permissions
│
├── docs/                          # Setup documentation
│   ├── FIREBASE_SETUP.md
│   ├── BROKER_TLS_SETUP.md
│   ├── ESP32_ATTESTATION_SETUP.md
│   ├── ESP32_MDNS_SETUP.md
│   ├── ESP32_FIRMWARE_NOTES.md
│   └── FHIR_EXPORT_NOTES.md
│
└── server.py                      # Python MQTT broker reference
```

---

## 4. Core Features

### 4.1 Live ECG Monitoring
- Real-time waveform display at 25 Hz sample rate
- Custom `CustomPainter` with glow effects and gradient trace
- Long-press on trace to add manual annotations
- Connection quality overlay (latency, jitter, packet loss)

### 4.2 Heart Rate Display
- Animated BPM counter with digit-roll odometer
- Color-coded status: Normal (green), Abnormal (amber), Waiting (grey)
- Calm Zone arc visualization showing heart rate position
- Pulse animation synced to actual BPM

### 4.3 ML-Based Arrhythmia Detection
- Streams `MLResult` at ~1 Hz from ESP32 device
- Displays arrhythmia type and confidence
- Captures 10-second clips on anomaly detection
- Stores clips for later review

### 4.4 Alerting & SOS
- Configurable BPM thresholds (lower/upper bounds)
- Sustained tachycardia detection: >180 BPM for 30 seconds triggers full-screen SOS overlay
- Emergency SMS to configured contacts
- Alert throttling: max 1 per 5 seconds

### 4.5 Session Recording & History
- Records sessions with start/end times
- Tracks: avg/min/max BPM, HRV metrics (SDNN, RMSSD), anomaly count
- Displays session list with mini sparkline waveforms
- Compare up to 2 sessions side-by-side

### 4.6 HRV Analytics
- SDNN and RMSSD trend charts over 7/30/90 days
- Personal baseline tracking (requires 7 sessions)
- Coherence score display
- Connection quality overlay on charts

### 4.7 HRV Coherence Training
- 12-second breathing cycle: 4s inhale, 1s hold, 6s exhale, 1s hold
- Animated expanding/contracting circle
- Real-time coherence score based on RMSSD
- Records training sessions

### 4.8 Security Layers
1. **TLS 1.3** — MQTT over SSL with CA certificate validation
2. **Device Attestation** — HMAC-SHA256 challenge-response, device binding
3. **Replay Guard** — Nonce validation, 5-second timestamp window, duplicate detection
4. **Sequence Gap Monitoring** — Alerts on MQTT sequence gaps
5. **Security Audit Log** — All security events logged to Isar

### 4.9 Export & Sharing
- Clinical PDF report generation with session details
- FHIR R4 observation export (planned)
- QR code sharing for session data transfer
- Share via native OS share dialog

### 4.10 Device Discovery
- mDNS-based ESP32 device discovery on local network
- Device binding with attestation secret storage
- Caregiver device pairing for alert forwarding

---

## 5. Architecture & Data Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                        FRONTEND (Flutter)                            │
│                                                                     │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────────────────┐   │
│  │   Screens   │◄──│  Riverpod   │◄──│  Stream Providers      │   │
│  │  (Widgets) │   │  Providers  │   │  (vitals, ml, status) │   │
│  └─────────────┘   └─────────────┘   └─────────────────────────┘   │
│         │                                               ▲            │
│         │                 ┌─────────────────────────────┘            │
│         │                 │                                          │
│         ▼                 ▼                                          │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────────────────┐   │
│  │  GoRouter   │   │  Security   │   │  Alert Service         │   │
│  │  (Routes)   │   │  (Attest,   │   │  (Threshold, SOS)      │   │
│  │             │   │   Replay)    │   │                        │   │
│  └─────────────┘   └─────────────┘   └─────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ MQTT (TLS 1.3)
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     ESP32 HARDWARE (Device)                        │
│                                                                     │
│  • ECG ADC (12-bit, 0-4095)                                        │
│  • Real-time PQRST generation                                       │
│  • On-device ML arrhythmia detection                               │
│  • HMAC-SHA256 attestation                                         │
│  • MQTT client (QoS 0/1)                                           │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              │ Optional fallback
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    MOCK DATA SERVICE (Dev)                          │
│                                                                     │
│  • Generates synthetic PQRST at 25 Hz                              │
│  • BPM drifts 62-88 BPM with sine wave                             │
│  • Simulates ML results (Normal / PAC Detected)                    │
│  • Default ON — app works without ESP32                            │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### State Management Flow

```
User Action
    │
    ▼
Widget reads Provider (ref.watch())
    │
    ├──► AsyncNotifier: MQTT connection, Auth state
    ├──► StateNotifier: Theme, preferences, connection quality
    ├──► StreamProvider: Vitals stream (auto-switches mock/live)
    └──► Provider: Services (StorageService, AlertService, etc.)
              │
              ▼
        Isar Database
        (Sessions, Annotations, Audit Logs, Baselines)
```

### Routing Flow (GoRouter)

```
App Launch
    │
    ▼
/splash (2.8s animation)
    │
    ├──► Redirect: consent_given? → /consent : continue
    │
    ▼
Check auth state
    │
    ├──► unknown → stay on /splash
    ├──► unauthenticated → /login
    ├──► authenticated + onboarding_complete → /monitor
    └──► authenticated + !onboarding_complete → /onboarding
```

### MQTT Data Flow

```
ESP32 publishes to topics:
  • ecg/device/{id}/vitals      → VitalsFrame (25 Hz)
  • ecg/device/{id}/ml          → MLResult (~1 Hz)
  • ecg/device/{id}/status_relay → Device status

Flutter subscribes and:
  1. Validates nonce/timestamp (ReplayGuard)
  2. Updates connection quality metrics
  3. Checks alert thresholds
  4. Writes to Isar (sessions, clips)
  5. Pushes to Riverpod streams → UI updates
```

---

## 6. Key Files

### Entry Point
| File | Description |
|------|-------------|
| `lib/main.dart` | App initialization: Firebase, Isar, Riverpod, GoRouter. Defines all routes, `RouterNotifier`, `AppLifecycleObserver`, `_ScaffoldWithBottomNavBar` shell. |

### Authentication
| File | Description |
|------|-------------|
| `lib/core/providers/auth_provider.dart` | `AuthNotifier` managing Firebase Phone Auth. States: `unknown`, `unauthenticated`, `awaitingOtp`, `authenticated`. Contains debugPrint for troubleshooting Firebase errors. |
| `lib/features/auth/otp_screen.dart` | OTP verification with `PinFieldAutoFill` from sms_autofill. Auto-submits on 6-digit entry, 30s resend countdown. |

### MQTT & Data
| File | Description |
|------|-------------|
| `lib/core/services/mqtt_service.dart` | `MqttService` AsyncNotifier managing TLS connection, exponential backoff reconnection (1s→2s→4s→...→30s), topic subscriptions. Exports `mqttServiceProvider`, `vitalsStreamProvider`, `mlStreamProvider`. |
| `lib/core/services/mock_data_service.dart` | `MockDataService` generating synthetic ECG. Gaussian PQRST model at 25 Hz. BPM drifts 62-88 via sine wave. |
| `lib/core/services/storage_service.dart` | Isar CRUD wrapper. Collections: EcgSession, User, AnomalyClip, EmergencyContact, SecurityAuditLog, etc. |

### Security
| File | Description |
|------|-------------|
| `lib/security/device_attestation_service.dart` | HMAC-SHA256 challenge-response. Sends challenge on `ecg/challenge/{deviceId}`, expects response on `ecg/attestation/{deviceId}` within 3s. Stores `DeviceBinding`. |
| `lib/security/replay_guard.dart` | `ReplayGuard` class. Maintains queue of last 1000 nonces. Validates timestamp within ±5s window. Tracks blocked packets. |
| `lib/security/session_key_manager.dart` | AES-256-GCM + ASCON-128 key management (stub). |

### Monitoring UI
| File | Description |
|------|-------------|
| `lib/features/monitor/widgets/live_ecg_card.dart` | `LiveEcgCard` with `SingleTickerProviderStateMixin`. Ticker advances `_currentIndex` at exactly 25 Hz (fixed from 60fps bug). `EcgPainter` renders trace with glow and gradient. Long-press for annotations. |
| `lib/features/monitor/widgets/ecg_painter.dart` | `EcgPainter` CustomPainter. Draws grid, ECG path (backwards from currentIndex), leading dot with bloom, annotation markers. Glow via `MaskFilter.blur`. |
| `lib/features/monitor/widgets/bpm_card.dart` | `BpmCard` with `_CalmZoneArcPainter`. Shows BPM with odometer animation, pulse animation synced to actual heart rate, color-coded status badge. |
| `lib/features/monitor/widgets/security_card.dart` | Displays 4 security layers: ESP32 eFuse, TLS 1.3, AES-256-GCM, Replay Guard. Shows connection quality metrics. |

### Alerts
| File | Description |
|------|-------------|
| `lib/features/alerts/alert_service.dart` | `AlertService` monitoring vitals stream. Checks BPM vs thresholds with baseline calibration. SOS: >180 BPM for 30 consecutive seconds triggers `EmergencySosEvent`. Throttles to 1 alert per 5s. |
| `lib/features/alerts/emergency_sos_overlay.dart` | Full-screen red overlay on SOS. Shows BPM, countdown to SMS, dismiss option. Dismissable only after BPM drops below threshold. |
| `lib/features/alerts/anomaly_capture_service.dart` | Maintains 300-frame buffer. On non-Normal ML result, captures clip if 15s elapsed since last capture. |

### Settings
| File | Description |
|------|-------------|
| `lib/features/settings/settings_screen.dart` | Single scrollable list with sections: User Profile, Display, MQTT Broker, Alerts, Security, About. Debug SOS simulation toggle. MQTT broker IP field (keyboard: url). |

### Analytics
| File | Description |
|------|-------------|
| `lib/features/analytics/hrv_analytics_service.dart` | Calculates trend data from sessions. Computes SDNN/RMSSD averages, best day, trend direction. |
| `lib/features/analytics/hrv_trend_screen.dart` | `SegmentedButton` for 7/30/90 day windows. Two `_LineCard` widgets for SDNN and RMSSD charts via fl_chart. |

### HRV Breathing
| File | Description |
|------|-------------|
| `lib/features/breathing/breathing_guide_screen.dart` | 12-second breathing cycle (4s inhale, 1s hold, 6s exhale, 1s hold). `TweenAnimationBuilder<Color?>` for smooth phase color transitions. Coherence score from RMSSD buffer. |

### Export
| File | Description |
|------|-------------|
| `lib/core/services/pdf_service.dart` | `PdfExportService` generates clinical PDF reports. Uses `pdf` package with `printing` for share/print. |
| `lib/features/export/fhir_export_service.dart` | FHIR R4 export (planned implementation stub). |
| `lib/features/export/qr_share_service.dart` | Encodes session metadata + trendline data into QR code. |

### Providers
| File | Description |
|------|-------------|
| `lib/providers/app_state_providers.dart` | App-wide providers: `tlsVerifiedProvider`, `deviceAttestedProvider`, `replayGuardActiveProvider`, `blockedPacketsProvider`, `sessionKeyStartedAtProvider`, `connectionQualityStateProvider`, preference notifiers (consent, onboarding), etc. |

### Theme
| File | Description |
|------|-------------|
| `lib/shared/theme/app_theme.dart` | Defines `AppTheme` class with `primary` (#00D4FF), `secondary` (#0066FF), `alert` (#FF3B5C), `warning` (#FFB800), `safe` (#00D68F). Dark and light `ThemeData` with Inter font. |

---

## 7. Database / Data Models

All models are Isar collections registered in `main.dart`. Field annotations use Isar v3 syntax (`@Index()`, `@Name()`).

### EcgSession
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
  List<double> trendlineData; // sampled waveform for sparkline
}
```

### User
```dart
@collection
class User {
  Id id = Isar.autoIncrement;
  @Index(unique: true) @Name('phoneIdx') String phone;
  String? name, gender;
  int? age;
  String? pendingOtp;
  DateTime? otpGeneratedAt;
  bool isVerified;
  DateTime createdAt;
}
```

### VitalsFrame (Not persisted — runtime only)
```dart
class VitalsFrame {
  final String deviceId;
  final int rawValue;     // ADC value 0-4095
  final int bpm;
  final bool leadsOff;
  final int seq;
  final int seqGap;
  final int serverTs;
  final String nonce;
  final int timestampMs;
  final DateTime receivedAt;
}
```

### MLResult (Not persisted — runtime only)
```dart
class MLResult {
  final String deviceId;
  final int seq;
  final String arrhythmia;    // e.g. "Normal", "PAC Detected"
  final double confidence;    // 0.0 - 1.0
  final double stressIndex;   // 0-100
  final double sdnn, rmssd;   // HRV metrics
  final bool noiseFlag;
  final double mlLatencyMs;
  final String nonce;
  final int timestampMs;
}
```

### SecurityAuditLog
```dart
@collection
class SecurityAuditLog {
  Id id = Isar.autoIncrement;
  @Index() DateTime timestamp;
  @Index() String eventType;  // e.g. "BIOMETRIC_AUTH", "TLS_FAIL"
  String severity;             // "info", "warn", "critical"
  String description;
  String? metadata;           // JSON string for extra data
}
```

### AnomalyClip
```dart
@collection
class AnomalyClip {
  Id id = Isar.autoIncrement;
  @Index() DateTime timestamp;
  String anomalyType;         // e.g. "PAC Detected"
  int peakBpm;
  List<int> ecgData;          // 10 seconds = 250 samples at 25 Hz
}
```

### UserBaseline
```dart
@collection
class UserBaseline {
  Id id = Isar.autoIncrement;
  double restingHR, sdnnBaseline, rmssdBaseline;
  DateTime? calibrationStartDate, calibrationEndDate;
  bool isCalibrated;
  int sessionCount;           // Must reach 7 for calibration
}
```

### DeviceBinding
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

### ConnectionQualityLog
```dart
@collection
class ConnectionQualityLog {
  Id id = Isar.autoIncrement;
  @Index() DateTime timestamp;
  double latencyMs, jitterMs;
  double packetLossPercent;
  double throughputPerSecond;
  double qualityScore;        // 0-100 composite
}
```

### OfflineBufferFrame
```dart
@collection
class OfflineBufferFrame {
  Id id = Isar.autoIncrement;
  @Index() String sessionId;
  @Index() int timestampMs;
  List<int> rawPoints;        // Multiple ADC samples
  int bpm;
  bool synced;
}
```

---

## 8. APIs & Integrations

### Firebase

**Project:** `ecg-suas`  
**Storage Bucket:** `ecg-suas.firebasestorage.app`

| Service | Usage |
|---------|-------|
| **Firebase Auth** | Phone OTP authentication. `firebase_auth` sends SMS, `sms_autofill` reads auto-fill. User stored in Isar `User` collection. |
| **Firebase Messaging** | Push notifications (configured but not actively used). |

### MQTT Broker

| Parameter | Default | Purpose |
|-----------|---------|---------|
| Protocol | MQTT over TLS | Encrypted telemetry transport |
| Default IP | `10.0.2.15` | Android emulator localhost mapping |
| Default Port | `8883` | TLS port |
| Client ID | `flutter_ecg_XXXXXX` | Random 6-char suffix |
| Keep Alive | 60s | Connection heartbeat |
| Reconnection | Exponential backoff (max 30s) | Auto-reconnect strategy |

**Topics:**
| Topic Pattern | QoS | Direction | Purpose |
|-------------|-----|----------|---------|
| `ecg/device/+/vitals` | 0 | ESP32 → App | Real-time ECG frames |
| `ecg/device/+/ml` | 0 | ESP32 → App | ML analysis results |
| `ecg/device/+/status_relay` | 1 | ESP32 → App | Device status |
| `ecg/challenge/{deviceId}` | 1 | App → ESP32 | Attestation challenge |
| `ecg/attestation/{deviceId}` | 1 | ESP32 → App | Attestation response |

### External Libraries

| Library | Purpose |
|---------|---------|
| **Google Fonts** | Inter font family (headlines, body) |
| **Smooth Page Indicator** | Onboarding worm-style page dots |
| **fl_chart** | HRV SDNN/RMSSD line charts |
| **qr_flutter / mobile_scanner** | Session QR sharing |
| **pdf / printing** | Clinical PDF report generation |
| **share_plus** | Native OS share sheet |

---

## 9. Environment & Config

### Required Setup Steps

#### 1. Firebase Configuration
```bash
# Place google-services.json in android/app/
# The file is already present: android/app/google-services.json
```

#### 2. MQTT Broker
```bash
# Default settings (no config needed for emulator):
MQTT Broker IP: 10.0.2.15   # Android emulator → host localhost
MQTT Broker Port: 8883       # TLS

# For physical device, configure IP in Settings → MQTT Broker
```

#### 3. ESP32 Device
```bash
# Certificate setup:
assets/certs/broker_ca.crt   # MQTT broker CA for TLS validation

# Configure ESP32 with:
# - MQTT broker address
# - TLS CA certificate
# - Device attestation secret
```

### Key SharedPreferences Keys

| Key | Type | Default | Purpose |
|-----|------|---------|---------|
| `is_dark_mode` | bool | true | Theme mode |
| `use_mock_data` | bool | true | Mock vs live MQTT |
| `mqtt_broker_ip` | String | 10.0.2.15 | Broker address |
| `mqtt_broker_port` | int | 8883 | Broker TLS port |
| `consent_given` | bool | false | Consent flag |
| `onboarding_complete` | bool | false | Onboarding flag |

### Android Permissions (AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.USE_FINGERPRINT" />
<uses-permission android:name="android.permission.CHANGE_WIFI_MULTICAST_STATE" />
```

### Build Targets
```gradle
minSdkVersion: 21        # From Firebase requirements
targetSdkVersion: 34     # Flutter default
compileSdkVersion: 34
```

---

## 10. Known Issues / TODOs

### Active Known Issues

1. **Biometric Authentication Removed**  
   The `local_auth` package integration was failing on some OS versions due to biometric hardware availability. Biometric authentication has been **completely removed** from the architecture. All screens that previously required biometric confirmation (export, FHIR sharing, QR sharing) now proceed directly without auth.

2. **Mock Data Default ON**  
   `use_mock_data` defaults to `true` in `settings_provider.dart`. This is intentional — the app works fully without an ESP32 broker for development/demo. Set to `false` in production to use live MQTT.

3. **Attestation Development Mode Default ON**  
   `attestationDevelopmentModeProvider` defaults to `true`. This bypasses hardware eFuse checks. Set to `false` in production with a properly provisioned ESP32.

4. **FHIR Export Stub**  
   `FhirExportService` in `lib/features/export/fhir_export_service.dart` is a planned feature stub. The `shareObservation()` method exists but FHIR R4 serialization is not fully implemented.

### Unfinished Features

1. **Caregiver Network** — Device pairing UI exists but backend pairing logic is incomplete
2. **Offline Buffer Sync** — `OfflineBufferFrame` model exists but offline → online sync is not implemented
3. **Push Notifications** — Firebase Messaging configured but not actively used for alert forwarding

### Debug Features (Development Only)

1. **Debug SOS Simulation** — `sosDebugSimulationProvider` in settings toggles artificial >180 BPM event for testing the SOS overlay
2. **Firebase Auth Debug Logging** — `auth_provider.dart` lines 90-121 contain `debugPrint` statements for troubleshooting OTP issues. Remove before production.

### Notes for Production Deployment

1. Set `useMockDataProvider` to `false`
2. Set `attestationDevelopmentModeProvider` to `false`
3. Remove `debugPrint` statements in `auth_provider.dart`
4. Configure real MQTT broker IP in settings
5. Ensure ESP32 has valid TLS CA cert for broker
6. Test Firebase OTP flow with real phone numbers (requires Firebase project configuration)
7. Verify Isar migrations if schema changes are made
8. Review `AnalysisOptions` for any `info`-level warnings before release
