/// Firebase Notification Service Package
///
/// A comprehensive notification service for Firebase Cloud Messaging
/// with image support for both Android and iOS platforms.
///
/// Easy to use - no dependency injection required!
///
/// Quick Start:
/// ```dart
/// // In main.dart
/// await FirebaseNotificationManager.initialize();
///
/// // Use anywhere
/// FirebaseNotificationManager.showNotification(message);
/// ```
library firebase_notification_service;

// Easy-to-use singleton manager (recommended)
export 'src/services/firebase_notification_manager.dart';

// Core service (for advanced users who want DI)
export 'src/services/notification_service.dart';

// Firebase Messaging handler (for advanced users)
export 'src/services/firebase_messaging_handler.dart';

// Configuration
export 'src/config/notification_config.dart';
export 'src/config/notification_constants.dart';

// Exceptions
export 'src/exceptions/notification_exception.dart';

// Interfaces (for advanced users)
export 'src/services/notification_service_interface.dart';
