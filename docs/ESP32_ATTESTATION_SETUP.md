# ESP32 Attestation Setup

## Phase 1 - Development

Store the HMAC key in NVS using `nvs_flash` so it can be updated while the firmware and app protocol are still changing.

## Phase 2 - Production (eFuse)

After end-to-end validation is complete, provision the final hardware key into eFuse using `esp_efuse_write_key`.

Warning: eFuse programming is irreversible. Do not burn the production key until firmware, challenge-response format, and demo hardware are locked.
