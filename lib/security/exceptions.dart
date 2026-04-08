// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
class CertificateValidationException implements Exception {
  CertificateValidationException(this.message);

  final String message;

  @override
  String toString() => 'CertificateValidationException: $message';
}
