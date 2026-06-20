class AppException implements Exception {
  final String message;
  final int? statusCode;

  AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ServerException extends AppException {
  ServerException([String message = 'Server error occurred'])
      : super(message);
}

class NetworkException extends AppException {
  NetworkException([String message = 'Network error occurred'])
      : super(message);
}

class AuthException extends AppException {
  AuthException([String message = 'Authentication failed'])
      : super(message);
}
