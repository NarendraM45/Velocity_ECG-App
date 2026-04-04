# ESP32 mDNS Setup

Configure the ESP32 firmware to advertise `_mqtt._tcp.local` on the local network.

- Set the hostname and instance name for the device.
- Publish the MQTT service with the broker port.
- Keep the service active after Wi-Fi reconnection so the Flutter app can rediscover the board without manual IP entry.
