<div align="center">

# Velocity ECG

### A mobile ECG monitoring showcase for Android

Explore ECG waveforms, vital-sign trends, and patient-focused monitoring tools in a polished Flutter app. Synthetic telemetry is included so the experience can be demonstrated without a connected device.

![Android](https://img.shields.io/badge/platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/built_with-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)

</div>

---

## What’s inside

- **Live monitor** — ECG waveform, heart-rate, signal, and device-status views.
- **Ready-to-show demo** — realistic synthetic telemetry starts enabled on a fresh install.
- **Monitoring history** — saved sessions, reports, and heart-rate variability trends.
- **Care and safety tools** — alert thresholds, emergency contacts, caregiver pairing, and anomaly review.
- **Device connectivity** — MQTT support for connecting to a compatible ECG device and broker.
- **Privacy-minded foundations** — local session storage and security-oriented device and transport components.

> **Demo data is simulated.** It is for demonstrating the interface only and must not be used for diagnosis, treatment, or clinical decisions.

## Run the Android app

### Requirements

- Flutter SDK with Dart **3.11.1 or later**
- Android Studio or Android SDK command-line tools
- An Android device or emulator
- A valid Firebase Android configuration at `android/app/google-services.json` (Firebase is initialized when the app starts)

### Launch

```bash
flutter pub get
flutter run
```

On first launch, complete the consent and onboarding screens and sign in. In **Settings**, leave synthetic/mock data enabled for an offline-friendly showcase, then open **Live Monitor**.

### Build an APK

```bash
flutter build apk --release
```

The current Android Gradle configuration uses the debug signing key for release builds. Configure a private release keystore before distributing an APK outside a local demonstration.

## Connect a live device

The app can switch from synthetic data to MQTT telemetry. A live demonstration needs a reachable broker, a compatible device publishing the expected ECG topics and payloads, and a valid broker CA certificate in `assets/certs/`. Configure the broker connection in the app’s settings before turning off mock data.

Live connectivity depends on your own broker and device setup; they are not bundled as a backend service in this Android showcase.

## Built with

| Area | Technology |
| --- | --- |
| App | Flutter and Dart |
| State management | Riverpod |
| Local persistence | Isar |
| Device messaging | MQTT |
| Authentication and messaging | Firebase |
| Charts and reporting | FL Chart, PDF |

## Project layout

```text
android/       Android application and native configuration
assets/certs/  Public CA certificates used for broker TLS
lib/           Flutter app, features, services, and security components
test/          Flutter tests
```

## Checks

```bash
flutter analyze
flutter test
```

## Safety note

Velocity ECG is a software showcase, not a medical device. Its simulated readings and prototype monitoring features have not been validated for clinical use. Do not rely on this app for diagnosis or emergency care.
