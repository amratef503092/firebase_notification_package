import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:dio/dio.dart';
import '../config/notification_config.dart';
import 'notification_service.dart';
import 'firebase_messaging_handler.dart';
import 'notification_service_interface.dart';

/// Easy-to-use singleton manager for Firebase notifications
///
/// This class provides a simple API that doesn't require dependency injection.
/// Just initialize it once and use it anywhere in your app.
///
/// Example:
/// ```dart
/// // Initialize once in main.dart
/// await FirebaseNotificationManager.initialize(
///   config: NotificationConfig(
///     defaultChannelId: 'my_app_notifications',
///     defaultChannelName: 'My App Notifications',
///   ),
///   onMessageReceived: (message) {
///     // Handle foreground notification
///     print('Notification received: ${message.notification?.title}');
///   },
///   onNotificationTap: (message) {
///     // Handle notification tap
///     Navigator.push(context, MaterialPageRoute(...));
///   },
///   onAppOpenedFromNotification: (message) {
///     // Handle app opened from notification
///     print('App opened from notification');
///   },
/// );
///
/// // Use anywhere in your app
/// FirebaseNotificationManager.showNotification(remoteMessage);
/// final token = await FirebaseNotificationManager.getToken();
/// ```
class FirebaseNotificationManager {
  static NotificationService? _notificationService;
  static FirebaseMessagingHandler? _firebaseMessagingHandler;
  static bool _isInitialized = false;

  // Callback functions for app developers
  static Function(RemoteMessage)? _onMessageReceived;
  static Function(RemoteMessage)? _onNotificationTapMessage;
  static Function(RemoteMessage)? _onAppOpenedFromNotification;
  static Future<void> Function(RemoteMessage)? _onBackgroundMessage;

  /// Private constructor to prevent instantiation
  FirebaseNotificationManager._();

  /// Initializes the notification service and Firebase Messaging
  ///
  /// Call this once in your app's main() or initState()
  ///
  /// [config] - Optional configuration for notifications
  /// [dio] - Optional Dio instance for image downloads
  /// [contextProvider] - Optional function to get BuildContext for error dialogs
  /// [onPermissionError] - Optional callback for permission errors
  /// [onNotificationTap] - Optional callback when notification is tapped (deprecated - use onNotificationTapMessage)
  /// [onMessageReceived] - Optional callback when notification is received in foreground
  /// [onNotificationTapMessage] - Optional callback when notification is tapped (with RemoteMessage)
  /// [onAppOpenedFromNotification] - Optional callback when app is opened from notification
  /// [onBackgroundMessage] - Optional callback for background messages (must be top-level function)
  static Future<void> initialize({
    NotificationConfig? config,
    Dio? dio,
    BuildContext? Function()? contextProvider,
    void Function(BuildContext, Object)? onPermissionError,
    void Function(BuildContext)?
    onNotificationTap, // Deprecated - use onNotificationTapMessage
    Function(RemoteMessage)? onMessageReceived,
    Function(RemoteMessage)? onNotificationTapMessage,
    Function(RemoteMessage)? onAppOpenedFromNotification,
    Future<void> Function(RemoteMessage)? onBackgroundMessage,
  }) async {
    if (_isInitialized) {
      debugPrint('⚠️ FirebaseNotificationManager already initialized');
      return;
    }

    try {
      // Store callbacks
      _onMessageReceived = onMessageReceived;
      _onNotificationTapMessage = onNotificationTapMessage;
      _onAppOpenedFromNotification = onAppOpenedFromNotification;
      _onBackgroundMessage = onBackgroundMessage;

      // Create notification service
      final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

      _notificationService = NotificationService(
        flutterLocalNotificationsPlugin: flutterLocalNotificationsPlugin,
        config: config,
        dio: dio,
        contextProvider: contextProvider,
        onPermissionError: onPermissionError,
        onNotificationTap: onNotificationTap, // For backward compatibility
        onNotificationTapMessage: onNotificationTapMessage,
      );

      // Initialize notification service
      await _notificationService!.initialize();

      // Create and initialize Firebase Messaging handler with callbacks
      _firebaseMessagingHandler = FirebaseMessagingHandler(
        firebaseMessaging: FirebaseMessaging.instance,
        notificationService: _notificationService!,
        onMessageReceived: _onMessageReceived,
        onNotificationTap: _onNotificationTapMessage,
        onAppOpenedFromNotification: _onAppOpenedFromNotification,
      );

      // Initialize Firebase Messaging
      await _firebaseMessagingHandler!.initialize();

      // Setup all listeners
      await _firebaseMessagingHandler!.setupAllListeners();

      // Setup background message handler if provided
      if (_onBackgroundMessage != null) {
        FirebaseMessaging.onBackgroundMessage(_backgroundMessageHandler);
      }

      _isInitialized = true;
      debugPrint('✅ FirebaseNotificationManager initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing FirebaseNotificationManager: $e');
      rethrow;
    }
  }

  /// Background message handler wrapper
  @pragma('vm:entry-point')
  static Future<void> _backgroundMessageHandler(RemoteMessage message) async {
    if (_onBackgroundMessage != null) {
      await _onBackgroundMessage!(message);
    }
  }

  /// Gets the Firebase Messaging token
  ///
  /// Returns null if not initialized or if token retrieval fails
  static Future<String?> getToken() async {
    if (!_isInitialized || _firebaseMessagingHandler == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return null;
    }
    return await _firebaseMessagingHandler!.getToken();
  }

  /// Shows a notification from Firebase RemoteMessage
  ///
  /// Automatically handles images if present in the message
  static Future<void> showNotification(RemoteMessage message) async {
    if (!_isInitialized || _notificationService == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _notificationService!.showNotification<RemoteMessage>(message);
  }

  /// Cancels a specific notification
  static Future<void> cancelNotification(RemoteMessage message) async {
    if (!_isInitialized || _notificationService == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _notificationService!.cancelNotification<RemoteMessage>(message);
  }

  /// Cancels all notifications
  static Future<void> cancelAllNotifications() async {
    if (!_isInitialized || _notificationService == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _notificationService!.cancelAllNotifications();
  }

  /// Creates a test notification
  static Future<void> createTestNotification() async {
    if (!_isInitialized || _notificationService == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _notificationService!.createNotificationTest(null);
  }

  /// Subscribes to a Firebase topic
  static Future<void> subscribeToTopic(String topic) async {
    if (!_isInitialized || _firebaseMessagingHandler == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _firebaseMessagingHandler!.subscribeToTopic(topic);
  }

  /// Unsubscribes from a Firebase topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    if (!_isInitialized || _firebaseMessagingHandler == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _firebaseMessagingHandler!.unsubscribeFromTopic(topic);
  }

  /// Deletes the Firebase token
  static Future<void> deleteToken() async {
    if (!_isInitialized || _firebaseMessagingHandler == null) {
      debugPrint('⚠️ FirebaseNotificationManager not initialized');
      return;
    }
    await _firebaseMessagingHandler!.deleteToken();
  }

  /// Checks if the manager is initialized
  static bool get isInitialized => _isInitialized;

  /// Gets the notification service instance (for advanced usage)
  static NotificationServiceInterface? get notificationService =>
      _notificationService;

  /// Gets the Firebase Messaging handler instance (for advanced usage)
  static FirebaseMessagingHandler? get firebaseMessagingHandler =>
      _firebaseMessagingHandler;

  /// Resets the manager (useful for testing)
  static void reset() {
    _notificationService = null;
    _firebaseMessagingHandler = null;
    _isInitialized = false;
    _onMessageReceived = null;
    _onNotificationTapMessage = null;
    _onAppOpenedFromNotification = null;
    _onBackgroundMessage = null;
  }
}
