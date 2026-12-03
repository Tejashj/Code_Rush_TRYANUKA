class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ServerException extends AppException {
  const ServerException([super.message = 'Server exception']);
}

class CacheException extends AppException {
  const CacheException([super.message = 'Cache exception']);
}

class AuthException extends AppException {
  const AuthException([super.message = 'Authentication exception']);
}
