/// Base class for all app-level exceptions (thrown in data layer).
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Remote API / network failures.
final class ServerException extends AppException {
  const ServerException({required this.statusCode, required String message})
      : super(message);
  final int statusCode;
}

/// Device has no internet connectivity.
final class NetworkException extends AppException {
  const NetworkException() : super('No internet connection.');
}

/// Request timed out.
final class TimeoutException extends AppException {
  const TimeoutException() : super('Request timed out.');
}

/// Server returned a malformed / unexpected payload.
final class ParseException extends AppException {
  const ParseException(super.message);
}

/// Firebase Auth specific errors.
final class AuthException extends AppException {
  const AuthException(super.message);
}

/// Firestore / Firebase data errors.
final class FirebaseDataException extends AppException {
  const FirebaseDataException(super.message);
}

/// Local cache read / write failure.
final class CacheException extends AppException {
  const CacheException(super.message);
}
