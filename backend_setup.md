# Backend & Server Setup Guide

This document tracks the external dependencies, server-side configurations, and Mosquitto broker setups required to make the Flutter decoupled MQTT architecture function perfectly.

## 1. Mosquitto Broker Configuration (Kali VM: 10.0.2.15)

By default, the Mosquitto broker on Linux rejects external connections and only allows `localhost`. You MUST update your `mosquitto.conf` to allow the Flutter app (and the ESP32) to connect over the network.

### Steps:
1. SSH into your Kali VM or open a terminal.
2. Edit the mosquitto config file: `sudo nano /etc/mosquitto/mosquitto.conf`
3. Add these two lines to the bottom of the file:
   ```text
   listener 1883 0.0.0.0
   allow_anonymous true
   ```
4. Restart the broker: `sudo systemctl restart mosquitto`

> **Security Note for Publication:** `allow_anonymous true` is used for internal local testbed development. In the production deployment section of your paper, specify that you utilize **TLS 1.3 mutual authentication (mTLS)** using X.509 certificates and disable anonymous access.

## 2. Python Flask / ESP32 Backend Changes

Since we migrated from WebSockets (Phase 1) to **MQTT (Phase 2+)**, your backend Python scripts (or ESP32 scripts) must be updated to publish to the Mosquitto broker instead of pushing through Flask WebSockets.

### ESP32 Publishing:
The ESP32 must publish to the following topics using a hardcoded `DEVICE_ID` (e.g., `ESP32_ALPHA_1`):

- **Stream 1 (Vitals):** `ecg/device/ESP32_ALPHA_1/vitals`
  - **Frequency:** 25 Hz 
  - **QoS:** 0 (Fire and forget, optimized for latency)
  - **Payload:**
    ```json
    {
      "device_id": "ESP32_ALPHA_1",
      "raw_value": 2048,
      "bpm": 72,
      "leads_off": false,
      "seq": 105,
      "seq_gap": 0,
      "server_ts": 1711717171000
    }
    ```

- **Stream 2 (ML Engine):** `ecg/device/ESP32_ALPHA_1/ml`
  - **Frequency:** Every 1-2 seconds (Asynchronous)
  - **QoS:** 0
  - **Payload:**
    ```json
    {
      "device_id": "ESP32_ALPHA_1",
      "seq": 105,
      "arrhythmia": "Normal",
      "confidence": 0.98,
      "stress_index": 12.4,
      "sdnn": 45.2,
      "rmssd": 30.1,
      "noise_flag": false,
      "ml_latency_ms": 45.0
    }
    ```

### Optional Status Relay:
If your Python server acts as a middleman for health checks, it can publish to:
- `ecg/device/ESP32_ALPHA_1/status_relay` (QoS 1)
