/// Constants used throughout the notification service
/// Centralizes magic numbers and configuration values
class NotificationConstants {
  /// Maximum notification ID value (Android limit)
  static const int maxNotificationId = 2147483647;

  /// Delay for terminated app initialization (ms)
  /// Ensures widget tree is built before navigation
  static const int terminatedAppDelayMs = 1500;

  /// Delay for context availability check (ms)
  /// Used as fallback if context isn't ready immediately
  static const int contextCheckDelayMs = 500;

  /// Maximum number of stored notification messages
  /// Prevents memory leak from unlimited map growth
  static const int maxStoredMessages = 100;

  /// Default notification ID for test notifications
  static const int testNotificationId = 0;

  // Image format signatures
  /// PNG file signature bytes
  static const List<int> pngSignature = [0x89, 0x50, 0x4E, 0x47];

  /// GIF file signature bytes
  static const List<int> gifSignature = [0x47, 0x49, 0x46, 0x38];

  /// JPEG file signature bytes
  static const List<int> jpegSignature = [0xFF, 0xD8, 0xFF];

  /// WebP file signature bytes (RIFF header)
  static const List<int> webpSignature = [0x52, 0x49, 0x46, 0x46];

  /// WebP file signature bytes (WEBP footer)
  static const List<int> webpFooter = [0x57, 0x45, 0x42, 0x50];

  /// Offset for WebP footer signature check
  static const int webpFooterOffset = 8;

  /// Minimum bytes required for image format detection
  static const int minBytesForFormatDetection = 4;

  /// Minimum bytes required for WebP detection
  static const int minBytesForWebpDetection = 12;

  /// Private constructor to prevent instantiation
  NotificationConstants._();
}
