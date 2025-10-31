/// Interface for notification service operations
/// This allows for easy mocking and testing
abstract class NotificationServiceInterface {
  /// Initializes the notification service
  Future<void> initialize();

  /// Requests notification permissions
  Future<void> requestPermissions();

  /// Cancels all notifications
  Future<void> cancelAllNotifications();

  /// Cancels a specific notification
  Future<void> cancelNotification<T>(T notification);

  /// Shows a notification
  Future<void> showNotification<T>(T notification);

  /// Creates a test notification
  Future<void> createNotificationTest<T>(T notification);
}
