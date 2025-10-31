/// Configuration class for notification service customization
///
/// This class provides all configurable options for the notification service.
/// Use this to customize notification behavior, appearance, and error handling.
class NotificationConfig {
  /// Default channel ID for Android notifications
  final String defaultChannelId;

  /// Default channel name for Android notifications
  final String defaultChannelName;

  /// Default channel description
  final String defaultChannelDescription;

  /// Channel description for image notifications
  final String imageChannelDescription;

  /// Default icon resource name for Android
  final String defaultIcon;

  /// Attachment identifier for iOS
  final String attachmentIdentifier;

  /// Error dialog title
  final String errorTitle;

  /// Error message text
  final String errorMessage;

  /// Settings prompt message
  final String settingsMessage;

  /// Cancel button text
  final String cancelButton;

  /// Open settings button text
  final String openSettingsButton;

  /// Minimum base64 string length to be considered valid
  final int minBase64Length;

  /// Supported image file extensions
  final List<String> supportedImageExtensions;

  /// Data payload keys to check for image URLs
  final List<String> dataPayloadImageKeys;

  const NotificationConfig({
    this.defaultChannelId = 'default_channel',
    this.defaultChannelName = 'Default Channel',
    this.defaultChannelDescription = 'Default notification channel',
    this.imageChannelDescription = 'Notifications with images',
    this.defaultIcon = '@mipmap/ic_launcher',
    this.attachmentIdentifier = 'image',
    this.errorTitle = 'Error',
    this.errorMessage =
        'An error occurred while requesting notification permissions.',
    this.settingsMessage =
        'Please open notification settings to enable notifications manually.',
    this.cancelButton = 'Cancel',
    this.openSettingsButton = 'Open Settings',
    this.minBase64Length = 100,
    this.supportedImageExtensions = const ['jpg', 'jpeg', 'png', 'gif'],
    this.dataPayloadImageKeys = const [
      'image',
      'imageUrl',
      'image_url',
      'picture',
      'photo',
    ],
  });

  /// Creates a copy with modified values
  NotificationConfig copyWith({
    String? defaultChannelId,
    String? defaultChannelName,
    String? defaultChannelDescription,
    String? imageChannelDescription,
    String? defaultIcon,
    String? attachmentIdentifier,
    String? errorTitle,
    String? errorMessage,
    String? settingsMessage,
    String? cancelButton,
    String? openSettingsButton,
    int? minBase64Length,
    List<String>? supportedImageExtensions,
    List<String>? dataPayloadImageKeys,
  }) {
    return NotificationConfig(
      defaultChannelId: defaultChannelId ?? this.defaultChannelId,
      defaultChannelName: defaultChannelName ?? this.defaultChannelName,
      defaultChannelDescription:
          defaultChannelDescription ?? this.defaultChannelDescription,
      imageChannelDescription:
          imageChannelDescription ?? this.imageChannelDescription,
      defaultIcon: defaultIcon ?? this.defaultIcon,
      attachmentIdentifier: attachmentIdentifier ?? this.attachmentIdentifier,
      errorTitle: errorTitle ?? this.errorTitle,
      errorMessage: errorMessage ?? this.errorMessage,
      settingsMessage: settingsMessage ?? this.settingsMessage,
      cancelButton: cancelButton ?? this.cancelButton,
      openSettingsButton: openSettingsButton ?? this.openSettingsButton,
      minBase64Length: minBase64Length ?? this.minBase64Length,
      supportedImageExtensions:
          supportedImageExtensions ?? this.supportedImageExtensions,
      dataPayloadImageKeys: dataPayloadImageKeys ?? this.dataPayloadImageKeys,
    );
  }
}
