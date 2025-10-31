import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../config/notification_constants.dart';
import 'notification_service_interface.dart';

/// Handler for Firebase Cloud Messaging operations
/// Integrates Firebase Messaging with the notification service
class FirebaseMessagingHandler {
  final FirebaseMessaging _firebaseMessaging;
  final NotificationServiceInterface _notificationService;
  final Function(RemoteMessage)? _onMessageReceived;
  final Function(RemoteMessage)? _onNotificationTap;
  final Function(RemoteMessage)? _onAppOpenedFromNotification;

  FirebaseMessagingHandler({
    required FirebaseMessaging firebaseMessaging,
    required NotificationServiceInterface notificationService,
    Function(RemoteMessage)? onMessageReceived,
    Function(RemoteMessage)? onNotificationTap,
    Function(RemoteMessage)? onAppOpenedFromNotification,
  }) : _firebaseMessaging = firebaseMessaging,
       _notificationService = notificationService,
       _onMessageReceived = onMessageReceived,
       _onNotificationTap = onNotificationTap,
       _onAppOpenedFromNotification = onAppOpenedFromNotification;

  /// Gets the Firebase Messaging token
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      debugPrint('Error getting Firebase token: $e');
      return null;
    }
  }

  /// Initializes Firebase Messaging and requests permissions
  Future<void> initialize() async {
    try {
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        throw Exception('Notification permission not granted');
      }
    } catch (e) {
      debugPrint('Error initializing Firebase Messaging: $e');
      rethrow;
    }
  }

  /// Sets up listener for foreground messages
  /// Call this after initialization
  void setupForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📬 Foreground message received: ${message.messageId}');

      // Call user's callback if provided
      if (_onMessageReceived != null) {
        _onMessageReceived(message);
      }

      // Always show notification
      _notificationService.showNotification<RemoteMessage>(message);
    });
  }

  /// Sets up listener for when app is opened from notification
  /// Call this after initialization
  void setupOnMessageOpenedApp() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📬 App opened from notification: ${message.messageId}');

      // Call onNotificationTapMessage callback (works for both foreground and background)
      if (_onNotificationTap != null) {
        _onNotificationTap(message);
      }

      // Also call onAppOpenedFromNotification callback for compatibility
      if (_onAppOpenedFromNotification != null) {
        _onAppOpenedFromNotification(message);
      }

      // Don't show notification again - it was already shown by the system
    });
  }

  /// Handles initial message (when app was opened from terminated state)
  /// Call this after initialization
  /// Note: For terminated apps, we need to delay to ensure widget tree is built
  Future<void> handleInitialMessage() async {
    try {
      final initialMessage = await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint(
          '📬 Initial message (terminated): ${initialMessage.messageId}',
        );

        // For terminated apps, delay to ensure widget tree is fully built
        // Use post-frame callback to ensure navigation works properly
        // Delay allows app initialization to complete before attempting navigation
        Future.delayed(
          Duration(milliseconds: NotificationConstants.terminatedAppDelayMs),
          () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              // Call onNotificationTapMessage callback (works for both foreground and background)
              final onNotificationTap = _onNotificationTap;
              if (onNotificationTap != null) {
                onNotificationTap(initialMessage);
                debugPrint(
                  '✅ Called onNotificationTapMessage for terminated app',
                );
              }

              // Also call onAppOpenedFromNotification callback for compatibility
              final onAppOpenedFromNotification = _onAppOpenedFromNotification;
              if (onAppOpenedFromNotification != null) {
                onAppOpenedFromNotification(initialMessage);
                debugPrint(
                  '✅ Called onAppOpenedFromNotification for terminated app',
                );
              }
            });
          },
        );

        // Don't show notification again - user already saw it when they tapped
      }
    } catch (e) {
      debugPrint('Error handling initial message: $e');
    }
  }

  /// Sets up all Firebase Messaging listeners
  /// Convenience method that sets up all listeners at once
  Future<void> setupAllListeners() async {
    setupForegroundMessages();
    setupOnMessageOpenedApp();
    await handleInitialMessage();
  }

  /// Subscribes to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      debugPrint('✅ Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribes from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      debugPrint('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic: $e');
    }
  }

  /// Deletes the token
  Future<void> deleteToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      debugPrint('✅ Firebase token deleted');
    } catch (e) {
      debugPrint('Error deleting token: $e');
    }
  }
}
