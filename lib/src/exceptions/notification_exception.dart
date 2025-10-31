/// Custom exception for notification-related errors
class NotificationException implements Exception {
  /// Error message
  final String message;

  /// Original error that caused this exception
  final Object? originalError;

  const NotificationException(this.message, [this.originalError]);

  @override
  String toString() =>
      'NotificationException: $message'
      '${originalError != null ? '\nOriginal error: $originalError' : ''}';
}
