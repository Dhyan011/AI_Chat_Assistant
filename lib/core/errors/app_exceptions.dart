/// Base exception class for the application.
///
/// All application-specific exceptions extend this class to provide
/// consistent error handling and user-friendly error messages.
abstract class AppException implements Exception {
  /// The human-readable error message.
  final String message;

  /// Creates an [AppException] with the given [message].
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Thrown when a network request fails due to connectivity issues.
class NetworkException extends AppException {
  /// Creates a [NetworkException] with an optional custom [message].
  const NetworkException([
    String message = 'No internet connection. Please check your network.',
  ]) : super(message);
}

/// Thrown when an API key is invalid or authentication fails.
class AuthenticationException extends AppException {
  /// Creates an [AuthenticationException] with an optional custom [message].
  const AuthenticationException([
    String message = 'Invalid API key. Please check your settings.',
  ]) : super(message);
}

/// Thrown when the AI provider's rate limit has been exceeded.
class RateLimitException extends AppException {
  /// Creates a [RateLimitException] with an optional custom [message].
  const RateLimitException([
    String message =
        'Rate limit reached. Please wait a moment before trying again.',
  ]) : super(message);
}

/// Thrown when a network request times out.
class ServerTimeoutException extends AppException {
  /// Creates a [ServerTimeoutException] with an optional custom [message].
  const ServerTimeoutException([
    String message =
        'Request timed out. The server took too long to respond.',
  ]) : super(message);
}

/// Thrown when the AI provider returns an unexpected or malformed response.
class InvalidResponseException extends AppException {
  /// Creates an [InvalidResponseException] with an optional custom [message].
  const InvalidResponseException([
    String message = 'Unexpected response from the AI provider.',
  ]) : super(message);
}

/// Thrown when a local storage operation (e.g. SQLite) fails.
class LocalStorageException extends AppException {
  /// Creates a [LocalStorageException] with an optional custom [message].
  const LocalStorageException([
    String message = 'Failed to save data locally.',
  ]) : super(message);
}
