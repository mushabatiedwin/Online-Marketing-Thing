/// Custom exception for invalid input validation
class InvalidInputException implements Exception {
  final String message;

  InvalidInputException(this.message);

  @override
  String toString() => 'InvalidInputException: $message';
}

/// Custom exception for chat service errors
class ChatServiceException implements Exception {
  final String message;
  final dynamic error;

  ChatServiceException(this.message, [this.error]);

  @override
  String toString() {
    if (error != null) {
      return 'ChatServiceException: $message (Error: $error)';
    }
    return 'ChatServiceException: $message';
  }
}

/// Custom exception for network-related errors
class NetworkException implements Exception {
  final String message;
  final int? statusCode;

  NetworkException(this.message, [this.statusCode]);

  @override
  String toString() {
    if (statusCode != null) {
      return 'NetworkException: $message (Status Code: $statusCode)';
    }
    return 'NetworkException: $message';
  }
}