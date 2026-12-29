class RateServiceException implements Exception {
  const RateServiceException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}
