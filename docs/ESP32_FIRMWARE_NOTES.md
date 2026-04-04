# ESP32 Firmware Notes

Every JSON packet published by the ESP32 must include:

- `nonce`: UUID v4 style unique nonce per packet
- `timestamp_ms`: Unix epoch timestamp in milliseconds

The Flutter app silently drops packets that are missing either field, reuse a nonce, or arrive outside the 5 second replay window.
