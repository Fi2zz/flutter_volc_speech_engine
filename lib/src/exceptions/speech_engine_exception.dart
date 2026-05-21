/// Exception thrown by the Volcengine Speech Engine.
class SpeechEngineException implements Exception {
  /// Error code returned by the native SDK.
  final int code;

  /// Human-readable error description.
  final String message;

  /// Additional error details from the SDK.
  final String? details;

  const SpeechEngineException({
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() =>
      'SpeechEngineException(code: $code, message: $message, details: $details)';
}

/// Exception thrown when the engine is in an invalid state for an operation.
class InvalidEngineStateException implements Exception {
  final String message;

  const InvalidEngineStateException(this.message);

  @override
  String toString() => 'InvalidEngineStateException: $message';
}

/// Exception thrown when required configuration is missing or invalid.
class ConfigurationException implements Exception {
  final String message;

  const ConfigurationException(this.message);

  @override
  String toString() => 'ConfigurationException: $message';
}
