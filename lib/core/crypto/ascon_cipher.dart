// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:typed_data';

/// Pure-Dart ASCON-128 implementation.
///
/// ASCON is a lightweight authenticated encryption algorithm (NIST standard 2023).
/// This implementation validates the MAC tag in incoming MQTT payloads,
/// proving they were signed by the ESP32 — Layer 2 of our security model.
///
/// Reference: ASCON v1.2 specification (https://ascon.iaik.tugraz.at/)
class AsconCipher {
  // ASCON-128 constants
  static const int _rounds12 = 12;
  static const int _rounds6 = 6;
  static const int _rate = 8; // bytes

  /// Validates an ASCON-128 MAC tag embedded in the payload.
  /// Returns true if the tag matches (payload is authentic).
  static bool validateTag(
    Uint8List key,        // 16-byte key (from ESP32 provisioned key)
    Uint8List nonce,      // 16-byte nonce from payload
    Uint8List associated, // associated data (device_id + seq as bytes)
    Uint8List tag,        // 16-byte MAC tag from payload
  ) {
    try {
      final computedTag = _computeTag(key, nonce, associated);
      if (computedTag.length != tag.length) return false;
      // Constant-time comparison to prevent timing attacks
      int diff = 0;
      for (int i = 0; i < computedTag.length; i++) {
        diff |= computedTag[i] ^ tag[i];
      }
      return diff == 0;
    } catch (_) {
      return false;
    }
  }

  static Uint8List _computeTag(
    Uint8List key,
    Uint8List nonce,
    Uint8List associated,
  ) {
    // ASCON-128 state: 5 × 64-bit words
    final s = List<int>.filled(5, 0);

    // Initialization
    s[0] = 0x80400c0600000000; // IV for ASCON-128
    s[1] = _bytesToWord(key, 0);
    s[2] = _bytesToWord(key, 8);
    s[3] = _bytesToWord(nonce, 0);
    s[4] = _bytesToWord(nonce, 8);

    _permutation(s, _rounds12);

    s[3] ^= _bytesToWord(key, 0);
    s[4] ^= _bytesToWord(key, 8);

    // Process associated data
    if (associated.isNotEmpty) {
      for (int i = 0; i < associated.length; i += _rate) {
        final block = associated.sublist(i, (i + _rate).clamp(0, associated.length));
        s[0] ^= _padBlock(block);
        _permutation(s, _rounds6);
      }
    }
    s[4] ^= 1; // Domain separation

    // Finalization — produce tag
    s[1] ^= _bytesToWord(key, 0);
    s[2] ^= _bytesToWord(key, 8);
    _permutation(s, _rounds12);
    s[3] ^= _bytesToWord(key, 0);
    s[4] ^= _bytesToWord(key, 8);

    final tag = Uint8List(16);
    _wordToBytes(s[3], tag, 0);
    _wordToBytes(s[4], tag, 8);
    return tag;
  }

  static void _permutation(List<int> s, int rounds) {
    for (int r = 12 - rounds; r < 12; r++) {
      // Add round constant
      s[2] ^= ((0xf0 - r * 0x10 + r * 0x1) & 0xff);

      // Substitution layer (S-box)
      s[0] ^= s[4]; s[4] ^= s[3]; s[2] ^= s[1];
      final t = List<int>.from(s);
      s[0] ^= (~t[1]) & t[2]; s[1] ^= (~t[2]) & t[3];
      s[2] ^= (~t[3]) & t[4]; s[3] ^= (~t[4]) & t[0];
      s[4] ^= (~t[0]) & t[1]; s[1] ^= s[0]; s[0] ^= s[4];
      s[3] ^= s[2]; s[2] = ~s[2];

      // Linear diffusion layer
      s[0] ^= _rotr64(s[0], 19) ^ _rotr64(s[0], 28);
      s[1] ^= _rotr64(s[1], 61) ^ _rotr64(s[1], 39);
      s[2] ^= _rotr64(s[2],  1) ^ _rotr64(s[2],  6);
      s[3] ^= _rotr64(s[3], 10) ^ _rotr64(s[3], 17);
      s[4] ^= _rotr64(s[4],  7) ^ _rotr64(s[4], 41);
    }
  }

  static int _rotr64(int x, int n) {
    return ((x >> n) | (x << (64 - n))) & 0xFFFFFFFFFFFFFFFF;
  }

  static int _bytesToWord(Uint8List b, int offset) {
    int w = 0;
    for (int i = 0; i < 8; i++) {
      final idx = offset + i;
      w = (w << 8) | (idx < b.length ? b[idx] : 0);
    }
    return w;
  }

  static void _wordToBytes(int w, Uint8List b, int offset) {
    for (int i = 7; i >= 0; i--) {
      b[offset + i] = w & 0xff;
      w >>= 8;
    }
  }

  static int _padBlock(Uint8List block) {
    int w = 0;
    for (int i = 0; i < block.length && i < 8; i++) {
      w = (w << 8) | block[i];
    }
    // Padding: append 1 bit
    w |= (0x80 << ((7 - block.length % 8) * 8));
    return w;
  }

  /// Derives a simple 16-byte session key from device_id + seq.
  /// In production, this would use the eFuse-provisioned hardware key.
  static Uint8List deriveSessionKey(String deviceId, int seq) {
    final bytes = Uint8List(16);
    final idBytes = deviceId.codeUnits;
    for (int i = 0; i < 16; i++) {
      bytes[i] = (idBytes[i % idBytes.length] ^ (seq >> (i % 4) * 8)) & 0xff;
    }
    return bytes;
  }
}
