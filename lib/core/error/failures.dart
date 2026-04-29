import 'package:equatable/equatable.dart';

/// Domain‑layer failure hierarchy — repositories return these via Either<Failure, T>.
sealed class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error occurred.']);
  final int? statusCode = null;
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super('No internet connection.');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('Request timed out. Please retry.');
}

final class ParseFailure extends Failure {
  const ParseFailure([super.message = 'Failed to parse response.']);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication error.']);
}

final class FirebaseFailure extends Failure {
  const FirebaseFailure([super.message = 'Firebase operation failed.']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error.']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
