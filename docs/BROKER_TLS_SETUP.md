# Broker TLS Setup

The broker is a Linux server running a Python-based MQTT broker with TLS enabled by the infrastructure owner.

## Extract the CA certificate

```bash
openssl s_client -connect <host>:<port> -showcerts
```

Copy the CA certificate block into `broker_ca.crt`.

## Verify the certificate

```bash
openssl x509 -in broker_ca.crt -text -noout
```

Confirm the subject, issuer, validity window, and fingerprint match the live broker certificate.

## Copy into Flutter assets

Place the verified file at `assets/certs/broker_ca.crt`.
If the broker certificate rotates, replace this asset before reconnecting the app.
