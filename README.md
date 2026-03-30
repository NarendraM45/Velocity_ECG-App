# ESG SUAS Real-time Monitor

## Documentation
- [Security Model Configuration (mTLS/Encryption)](security.md)
- [Backend MQTT & ESP32 Integration Setup](backend_setup.md)

## Architecture
This project utilizes an asynchronous decoupled MQTT pipeline running 60fps local rendering against a 25Hz hardware heartbeat, decoupled from AI/ML async evaluation streams. 
- State Management: `Riverpod`
- Local DB: `Isar` (NoSQL)
- Networking: `MQTT`

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
