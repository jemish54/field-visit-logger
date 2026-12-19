/// Outcome of an operation that can fail in an expected way (e.g. network I/O).
///
/// Callers `switch` over it exhaustively instead of catching exceptions.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Why an operation failed. The sync engine treats the two kinds differently.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

/// The request never reached the server: keep the visit queued, burn no attempt.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No connection']);
}

/// The server answered with an error: counts as a sync attempt and is retried.
final class ServerFailure extends Failure {
  const ServerFailure(this.statusCode) : super('Server error $statusCode');
  final int statusCode;
}

/// The client threw instead of answering (a timeout, a broken socket): handled
/// like a server error, so the visit is retried and never stuck mid-upload.
final class UnexpectedFailure extends Failure {
  UnexpectedFailure(Object error) : super('$error');
}
