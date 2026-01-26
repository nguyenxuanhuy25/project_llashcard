/// Base failure class
abstract class Failure {
  final String message;

  const Failure(this.message);
}

/// Network failure (no internet, timeout, etc.)
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network error']) : super(message);
}

/// Server failure (500, 503, etc.)
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error']) : super(message);
}

/// Unauthorized failure (401, token expired)
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([String message = 'Unauthorized']) : super(message);
}

/// Not found failure (404)
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Not found']) : super(message);
}

/// Validation failure (400, invalid input)
class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validation error'])
      : super(message);
}

/// Cache failure (local database error)
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error']) : super(message);
}
