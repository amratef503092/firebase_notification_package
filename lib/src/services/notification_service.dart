import 'dart:io';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:app_settings/app_settings.dart';
import 'package:dio/dio.dart';
import '../config/notification_config.dart';
import '../config/notification_constants.dart';
import '../exceptions/notification_exception.dart';
import '../processors/image_processor.dart';
import 'notification_service_interface.dart';

/// Top-level function for handling background notification responses
///
/// This must be a top-level or static function to be accessible as a Flutter entry point.
/// This is automatically called by the notification service when a background notification is tapped.
///
/// Note: For custom background handling, use the `onBackgroundMessage` callback
/// in `FirebaseNotificationManager.initialize()` instead of modifying this function.
@pragma('vm:entry-point')
Future<void> backgroundNotificationHandler(NotificationResponse details) async {
  debugPrint('Background notification tapped: ID=${details.id}');
  // This handler is provided as a default implementation
  // Custom handling should be done via callbacks in FirebaseNotificationManager
}

/// Main notification service implementation
class NotificationService implements NotificationServiceInterface {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final ImageProcessor _imageProcessor;
  final NotificationConfig _config;
  final Function(BuildContext, Object)? onPermissionError;
  final Function(BuildContext)? onNotificationTap; // Deprecated
  final Function(RemoteMessage)? onNotificationTapMessage;
  final BuildContext? Function()? contextProvider;

  // Store RemoteMessages by notification ID so we can retrieve them on tap
  // Limited size to prevent memory leaks
  final Map<int, RemoteMessage> _notificationMessages = {};

  NotificationService({
    required FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
    NotificationConfig? config,
    Dio? dio,
    this.onPermissionError,
    this.onNotificationTap, // Deprecated - for backward compatibility
    this.onNotificationTapMessage,
    this.contextProvider,
  }) : _flutterLocalNotificationsPlugin = flutterLocalNotificationsPlugin,
       _config = config ?? const NotificationConfig(),
       _imageProcessor = ImageProcessor(
         dio ?? Dio(),
         config ?? const NotificationConfig(),
       );

  @override
  Future<void> initialize() async {
    await requestPermissions();
    await _initializeNotificationPlugin();
  }

  /// Initializes the notification plugin with settings
  Future<void> _initializeNotificationPlugin() async {
    await _flutterLocalNotificationsPlugin.initialize(
      InitializationSettings(
        android: AndroidInitializationSettings(_config.defaultIcon),
        iOS: const DarwinInitializationSettings(),
      ),
      onDidReceiveBackgroundNotificationResponse: backgroundNotificationHandler,
      onDidReceiveNotificationResponse: _handleForegroundNotificationResponse,
    );
  }

  /// Handles foreground notification tap
  void _handleForegroundNotificationResponse(NotificationResponse details) {
    debugPrint(
      'Notification tapped: ID=${details.id}, Payload=${details.payload}',
    );

    // Try to get RemoteMessage from stored map using notification ID
    RemoteMessage? message;

    if (details.id != null) {
      message = _notificationMessages[details.id];
    }

    // If not found by ID, try to decode from payload
    if (message == null && details.payload != null) {
      try {
        final payloadData = jsonDecode(details.payload!);
        if (payloadData is Map && payloadData.containsKey('messageId')) {
          // Try to find by messageId from payload
          message = _notificationMessages.values.firstWhere(
            (msg) => msg.messageId == payloadData['messageId'],
            orElse: () => throw Exception('Message not found'),
          );
        }
      } catch (e) {
        debugPrint('Could not retrieve RemoteMessage from payload: $e');
      }
    }

    // Call new callback with RemoteMessage if available
    if (message != null && onNotificationTapMessage != null) {
      try {
        onNotificationTapMessage!(message);
        debugPrint('✅ Notification tap callback called with RemoteMessage');
        return; // Don't call old callback if new one worked
      } catch (e) {
        debugPrint('Error in notification tap callback: $e');
      }
    }

    // Call old callback for backward compatibility
    if (onNotificationTap != null) {
      final context = _getCurrentContext();
      if (context != null) {
        onNotificationTap!(context);
      }
    }
  }

  /// Gets current BuildContext (can be overridden in your app)
  BuildContext? _getCurrentContext() {
    if (contextProvider != null) {
      return contextProvider!();
    }
    // This should be implemented using your app's navigation service
    // Example: return NavigationService.currentContext;
    return null;
  }

  @override
  Future<void> requestPermissions() async {
    try {
      final platform = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (platform != null) {
        await platform.requestNotificationsPermission();
      }
    } on Exception catch (e) {
      _handlePermissionError(e);
    } catch (e) {
      _handlePermissionError(e);
    }
  }

  /// Handles permission error
  void _handlePermissionError(Object error) {
    if (onPermissionError != null) {
      final context = _getCurrentContext();
      if (context != null) {
        onPermissionError!(context, error);
        return;
      }
    }

    // Default error dialog
    _showDefaultPermissionErrorDialog(error);
  }

  /// Shows default permission error dialog
  void _showDefaultPermissionErrorDialog(Object error) {
    final context = _getCurrentContext();
    if (context == null) return;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(_config.errorTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_config.errorMessage),
            const SizedBox(height: 8),
            Text(_config.settingsMessage, style: const TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(_config.cancelButton),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              AppSettings.openAppSettings();
            },
            child: Text(_config.openSettingsButton),
          ),
        ],
      ),
    );
  }

  @override
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
    // Clear stored messages map
    _notificationMessages.clear();
  }

  @override
  Future<void> cancelNotification<T>(T notification) async {
    if (notification is RemoteMessage && notification.messageId != null) {
      final notificationId = notification.messageId!.hashCode;
      await _flutterLocalNotificationsPlugin.cancel(notificationId);
      // Remove from stored messages map
      _notificationMessages.remove(notificationId);
    }
  }

  @override
  Future<void> showNotification<T>(T notification) async {
    if (notification is RemoteMessage) {
      await _showFirebaseNotification(notification);
    }
  }

  /// Handles Firebase notification display with image support
  Future<void> _showFirebaseNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      if (notification == null) return;

      final imageUrl = _extractImageUrl(message);
      final notificationId = _generateNotificationId(message);

      final androidDetails = await _buildAndroidNotificationDetails(
        android: notification.android,
        notification: notification,
        imageUrl: imageUrl,
      );

      final iosDetails = await _buildIOSNotificationDetails(
        ios: notification.apple,
        notification: notification,
        imageUrl: imageUrl,
      );

      // Store the RemoteMessage so we can retrieve it when notification is tapped
      _storeNotificationMessage(notificationId, message);

      // Prepare payload with messageId for potential retrieval
      final payload = jsonEncode({
        'messageId': message.messageId,
        'notificationId': notificationId,
      });

      await _flutterLocalNotificationsPlugin.show(
        notificationId,
        notification.title ?? '',
        notification.body ?? '',
        NotificationDetails(android: androidDetails, iOS: iosDetails),
        payload: payload,
      );
    } on NotificationException catch (e) {
      _logError('Failed to show notification with image', e);
      await _showBasicNotification(message);
    } catch (e) {
      _logError('Unexpected error showing notification', e);
      await _showBasicNotification(message);
    }
  }

  /// Extracts image URL from Firebase message payload
  String? _extractImageUrl(RemoteMessage message) {
    // Priority 1: Platform-specific imageUrl
    final platformImageUrl =
        message.notification?.android?.imageUrl ??
        message.notification?.apple?.imageUrl;
    if (platformImageUrl != null && platformImageUrl.isNotEmpty) {
      return platformImageUrl;
    }

    // Priority 2: Data payload
    for (final key in _config.dataPayloadImageKeys) {
      final imageValue = message.data[key];
      if (imageValue != null && imageValue.toString().isNotEmpty) {
        final imageString = imageValue.toString();
        if (imageString.startsWith('http://') ||
            imageString.startsWith('https://') ||
            _imageProcessor.isBase64Image(imageString)) {
          return imageString;
        }
      }
    }

    return null;
  }

  /// Generates unique notification ID from message
  int _generateNotificationId(RemoteMessage message) {
    return message.messageId?.hashCode ??
        DateTime.now().millisecondsSinceEpoch %
            NotificationConstants.maxNotificationId;
  }

  /// Builds Android notification details with optional image
  Future<AndroidNotificationDetails> _buildAndroidNotificationDetails({
    required AndroidNotification? android,
    required RemoteNotification notification,
    required String? imageUrl,
  }) async {
    final channelId = android?.channelId ?? _config.defaultChannelId;
    final channelName = _config.defaultChannelName;

    final baseDetails = _createBaseAndroidDetails(
      channelId: channelId,
      channelName: channelName,
      android: android,
    );

    if (imageUrl == null || imageUrl.isEmpty) {
      return baseDetails;
    }

    try {
      final bigPicturePath = await _processImageForAndroid(imageUrl);

      if (bigPicturePath != null) {
        return _createImageAndroidDetails(
          channelId: channelId,
          channelName: channelName,
          android: android,
          notification: notification,
          bigPicturePath: bigPicturePath,
        );
      }
    } catch (e) {
      _logError('Error processing image for Android notification', e);
    }

    return baseDetails;
  }

  /// Creates base Android notification details
  AndroidNotificationDetails _createBaseAndroidDetails({
    required String channelId,
    required String channelName,
    required AndroidNotification? android,
  }) {
    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: _config.defaultChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      when: DateTime.now().millisecondsSinceEpoch,
      icon: android?.smallIcon ?? _config.defaultIcon,
    );
  }

  /// Creates Android notification details with image
  AndroidNotificationDetails _createImageAndroidDetails({
    required String channelId,
    required String channelName,
    required AndroidNotification? android,
    required RemoteNotification notification,
    required String bigPicturePath,
  }) {
    final bigPictureStyle = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath),
      largeIcon: FilePathAndroidBitmap(bigPicturePath),
      contentTitle: notification.title,
      summaryText: notification.body,
    );

    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: _config.imageChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      when: DateTime.now().millisecondsSinceEpoch,
      icon: android?.smallIcon ?? _config.defaultIcon,
      styleInformation: bigPictureStyle,
    );
  }

  /// Processes image for Android notification
  Future<String?> _processImageForAndroid(String imageUrl) async {
    if (_imageProcessor.isBase64Image(imageUrl)) {
      return await _imageProcessor.saveBase64Image(imageUrl);
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return await _imageProcessor.downloadImage(imageUrl);
    }

    if (File(imageUrl).existsSync()) {
      return imageUrl;
    }

    return null;
  }

  /// Builds iOS notification details with optional image
  Future<DarwinNotificationDetails> _buildIOSNotificationDetails({
    required AppleNotification? ios,
    required RemoteNotification notification,
    required String? imageUrl,
  }) async {
    List<DarwinNotificationAttachment>? attachments;

    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final localFilePath = await _processImageForIOS(imageUrl);
        if (localFilePath != null) {
          final validatedPath = await _validateIOSFilePath(localFilePath);
          if (validatedPath != null) {
            attachments = [
              DarwinNotificationAttachment(
                validatedPath,
                identifier: _config.attachmentIdentifier,
              ),
            ];
          }
        }
      } catch (e) {
        _logError('Error preparing iOS notification attachment', e);
      }
    }

    return DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.active,
      attachments: attachments,
    );
  }

  /// Processes image for iOS notification
  Future<String?> _processImageForIOS(String imageUrl) async {
    if (_imageProcessor.isBase64Image(imageUrl)) {
      return await _imageProcessor.saveBase64Image(imageUrl);
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return await _imageProcessor.downloadImage(imageUrl);
    }

    if (File(imageUrl).existsSync()) {
      return imageUrl;
    }

    return null;
  }

  /// Validates and ensures iOS file path has proper extension
  ///
  /// iOS notification attachments require files with valid image extensions.
  /// If the file doesn't have a supported extension, it will be renamed with .jpg.
  ///
  /// Returns null if file doesn't exist or is empty.
  Future<String?> _validateIOSFilePath(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        debugPrint('⚠️ File does not exist: $filePath');
        return null;
      }

      // Check if file already has valid iOS extension
      if (_imageProcessor.isValidIOSExtension(filePath)) {
        final stat = await file.stat();
        if (stat.size > 0) {
          return filePath;
        }
        debugPrint('⚠️ File is empty: $filePath');
        return null;
      }

      // Add default extension if missing (iOS requirement)
      final filePathWithExtension = '$filePath.jpg';
      try {
        final newFile = await file.rename(filePathWithExtension);
        final stat = await newFile.stat();

        if (stat.size > 0) {
          debugPrint(
            '✅ Renamed file with .jpg extension: $filePathWithExtension',
          );
          return filePathWithExtension;
        }
        debugPrint('⚠️ Renamed file is empty: $filePathWithExtension');
        return null;
      } catch (renameError) {
        // If rename fails, file might be in use or locked
        _logError('Error renaming file for iOS compatibility', renameError);
        return null;
      }
    } catch (e) {
      _logError('Error validating iOS file path', e);
      return null;
    }
  }

  /// Shows basic notification without image (fallback)
  Future<void> _showBasicNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final android = notification.android;
    final notificationId = _generateNotificationId(message);

    // Store the RemoteMessage so we can retrieve it when notification is tapped
    _storeNotificationMessage(notificationId, message);

    // Prepare payload with messageId for potential retrieval
    final payload = jsonEncode({
      'messageId': message.messageId,
      'notificationId': notificationId,
    });

    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      notification.title ?? '',
      notification.body ?? '',
      NotificationDetails(
        android: AndroidNotificationDetails(
          android?.channelId ?? _config.defaultChannelId,
          _config.defaultChannelName,
          importance: Importance.max,
          priority: Priority.high,
          icon: android?.smallIcon ?? _config.defaultIcon,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  @override
  Future<void> createNotificationTest<T>(T notification) async {
    await _flutterLocalNotificationsPlugin.show(
      0,
      'Test Notification',
      'This is a test notification',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _config.defaultChannelId,
          _config.defaultChannelName,
        ),
      ),
    );
  }

  /// Stores notification message with size limit to prevent memory leaks
  void _storeNotificationMessage(int notificationId, RemoteMessage message) {
    // Limit map size to prevent memory leaks
    if (_notificationMessages.length >=
        NotificationConstants.maxStoredMessages) {
      // Remove oldest entry (first key in insertion order)
      final oldestKey = _notificationMessages.keys.first;
      _notificationMessages.remove(oldestKey);
      debugPrint(
        '⚠️ Removed oldest notification (ID: $oldestKey) to prevent memory leak',
      );
    }
    _notificationMessages[notificationId] = message;
  }

  /// Logs errors (can be extended to use a proper logging service)
  void _logError(String message, Object error) {
    debugPrint('$message: $error');
  }
}
