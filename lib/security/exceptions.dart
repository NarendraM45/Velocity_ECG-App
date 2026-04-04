class CertificateValidationException implements Exception {
  CertificateValidationException(this.message);

  final String message;

  @override
  String toString() => 'CertificateValidationException: $message';
}
