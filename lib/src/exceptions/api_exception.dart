/// Base exception for AppMsgr SDK
class AppMsgrException implements Exception {
  final String message;

  AppMsgrException(this.message);

  @override
  String toString() => 'AppMsgrException: $message';
}

/// API-related exception
class ApiException extends AppMsgrException {
  final int statusCode;

  ApiException({
    required this.statusCode,
    required String message,
  }) : super(message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Network-related exception
class NetworkException extends AppMsgrException {
  NetworkException(String message) : super(message);

  @override
  String toString() => 'NetworkException: $message';
}

/// Authentication exception
class AuthException extends AppMsgrException {
  AuthException(String message) : super(message);

  @override
  String toString() => 'AuthException: $message';
}

/// Validation exception
class ValidationException extends AppMsgrException {
  final Map<String, List<String>>? errors;

  ValidationException(String message, {this.errors}) : super(message);

  @override
  String toString() {
    if (errors != null && errors!.isNotEmpty) {
      return 'ValidationException: $message\nErrors: $errors';
    }
    return 'ValidationException: $message';
  }
}
