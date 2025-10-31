# Firebase Notification Service

A comprehensive, production-ready Firebase Cloud Messaging (FCM) notification service package for Flutter applications with full image support for both Android and iOS platforms.

## ✨ Features

- ✅ **Complete FCM Integration**: Seamless Firebase Cloud Messaging support
- ✅ **Image Notifications**: Full support for images in notifications (URLs, Base64, local files)
- ✅ **Platform Support**: Works on both Android and iOS
- ✅ **Easy to Use**: No dependency injection required!
- ✅ **Configurable**: Highly customizable via configuration class
- ✅ **SOLID Principles**: Clean architecture following best practices
- ✅ **Type Safe**: Full type safety with Dart null-safety
- ✅ **Error Handling**: Comprehensive error handling with fallbacks

---

## 📦 Installation

### Step 1: Add the Package

Add this package to your `pubspec.yaml` file:

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_notification_service:
    git:
      url: https://github.com/amratef503092/firebase_notification_package.git
      ref: main
```

Or if you're using it locally:

```yaml
dependencies:
  firebase_notification_service:
    path: packages/firebase_notification_service
```

### Step 2: Install Dependencies

Run this command in your terminal:

```bash
flutter pub get
```

---

## 🚀 Quick Start (5 Minutes)

### Step 1: Initialize Firebase

In your `main.dart` file, make sure Firebase is initialized:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}
```

### Step 2: Initialize the Notification Service

In your `main.dart`, inside your app's initialization:

```dart
import 'package:firebase_notification_service/firebase_notification_service.dart';

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await FirebaseNotificationManager.initialize();
  }
  
  // ... rest of your code
}
```

### Step 3: Handle Notification Taps (Optional)

Add callbacks to handle when users tap on notifications:

```dart
Future<void> _initializeNotifications() async {
  await FirebaseNotificationManager.initialize(
    // Callback when user taps on notification
    onNotificationTapMessage: (RemoteMessage message) {
      print('User tapped notification: ${message.notification?.title}');
      
      // Navigate to a screen based on notification data
      final route = message.data['route'];
      if (route != null) {
        // Navigate to your screen
        // Example: Navigator.pushNamed(context, route);
      }
    },
  );
}
```

**That's it! 🎉 Your app now supports Firebase notifications!**

---

## 📝 Complete Setup Guide

### Step 1: Android Configuration

#### 1.1 Add Google Services Plugin

In your `android/app/build.gradle.kts` (or `build.gradle`):

```kotlin
plugins {
    id("com.android.application")
    id("com.google.gms.google-services")  // Add this line
    // ... other plugins
}

dependencies {
    // Import Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.4.0"))
    
    // Firebase products
    implementation("com.google.firebase:firebase-messaging")
    // ... other dependencies
}
```

In your `android/build.gradle.kts`:

```kotlin
plugins {
    id("com.google.gms.google-services") version "4.4.4" apply false
    // ... other plugins
}
```

#### 1.2 Add google-services.json

1. Download `google-services.json` from Firebase Console
2. Place it in: `android/app/google-services.json`

### Step 2: iOS Configuration

#### 2.1 Add GoogleService-Info.plist

1. Download `GoogleService-Info.plist` from Firebase Console
2. Place it in: `ios/Runner/GoogleService-Info.plist`

#### 2.2 Enable Push Notifications

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select **Runner** target
3. Go to **Signing & Capabilities**
4. Click **+ Capability**
5. Add **Push Notifications**
6. Add **Background Modes**
   - Enable **Remote notifications**

---

## 🎯 Detailed Implementation Guide

### Step 1: Basic Setup

Import the package and initialize:

```dart
import 'package:firebase_notification_service/firebase_notification_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize notifications
  await FirebaseNotificationManager.initialize();
  
  runApp(MyApp());
}
```

### Step 2: Custom Configuration

Customize notification settings:

```dart
await FirebaseNotificationManager.initialize(
  config: NotificationConfig(
    defaultChannelId: 'my_app_notifications',
    defaultChannelName: 'My App Notifications',
    defaultChannelDescription: 'Notifications from My App',
    defaultIcon: '@mipmap/ic_launcher',
  ),
);
```

### Step 3: Handle Foreground Notifications

When notification arrives while app is open:

```dart
await FirebaseNotificationManager.initialize(
  onMessageReceived: (RemoteMessage message) {
    print('Notification received in foreground: ${message.notification?.title}');
    
    // Show a custom dialog or update UI
    // The notification will still be displayed automatically
  },
);
```

### Step 4: Handle Notification Taps

When user taps on a notification:

```dart
await FirebaseNotificationManager.initialize(
  onNotificationTapMessage: (RemoteMessage message) {
    print('User tapped notification: ${message.notification?.title}');
    
    // Navigate to specific screen
    final route = message.data['route'] ?? message.data['screen'];
    
    if (route != null) {
      // Navigate using your navigation service
      // Example: NavigationService.navigateTo(route);
    } else {
      // Navigate to default screen
      // Example: NavigationService.navigateTo('/home');
    }
  },
);
```

### Step 5: Handle App Opened from Notification

When app is opened from a notification (background/terminated):

```dart
await FirebaseNotificationManager.initialize(
  onAppOpenedFromNotification: (RemoteMessage message) {
    print('App opened from notification: ${message.notification?.title}');
    
    // This is called when app is opened from notification
    // Navigation is already handled by onNotificationTapMessage
    // Use this for analytics, logging, etc.
  },
);
```

### Step 6: Get Firebase Token

Get the FCM token to send notifications to this device:

```dart
// Get token
final token = await FirebaseNotificationManager.getToken();
print('FCM Token: $token');

// Save token to your backend
// await apiService.saveDeviceToken(token);
```

### Step 7: Subscribe to Topics

Subscribe to Firebase topics for targeted notifications:

```dart
// Subscribe to a topic
await FirebaseNotificationManager.subscribeToTopic('news');

// Unsubscribe from a topic
await FirebaseNotificationManager.unsubscribeFromTopic('news');
```

---

## 📋 Complete Example

Here's a complete example implementation:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notification_service/firebase_notification_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Step 1: Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    try {
      // Step 2: Initialize Notification Service
      await FirebaseNotificationManager.initialize(
        // Step 3: Configure notification settings
        config: NotificationConfig(
          defaultChannelId: 'my_app_notifications',
          defaultChannelName: 'My App Notifications',
          defaultChannelDescription: 'Notifications from My App',
          defaultIcon: '@mipmap/ic_launcher',
        ),
        
        // Step 4: Handle foreground notifications
        onMessageReceived: (RemoteMessage message) {
          print('📬 Notification received: ${message.notification?.title}');
          // Update UI or show custom dialog
        },
        
        // Step 5: Handle notification taps
        onNotificationTapMessage: (RemoteMessage message) {
          print('👆 Notification tapped: ${message.notification?.title}');
          
          // Navigate based on notification data
          final route = message.data['route'];
          if (route != null) {
            // Navigate to route
            // Navigator.pushNamed(context, route);
          }
        },
        
        // Step 6: Handle app opened from notification
        onAppOpenedFromNotification: (RemoteMessage message) {
          print('🚀 App opened from notification');
          // Handle analytics, logging, etc.
        },
      );
      
      // Step 7: Get FCM token
      final token = await FirebaseNotificationManager.getToken();
      print('FCM Token: $token');
      
    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Test notification
            await FirebaseNotificationManager.createTestNotification();
          },
          child: Text('Test Notification'),
        ),
      ),
    );
  }
}
```

---

## 🖼️ Image Notifications

### Supported Image Formats

The package automatically handles images from:

- **URLs**: `http://` or `https://` URLs
- **Base64**: Base64 encoded images with or without data URI prefix
- **Local Files**: File paths on device

### Supported File Types

- JPEG/JPG
- PNG
- GIF
- WebP (converted to JPG for iOS compatibility)

### How to Send Image Notifications

#### From Firebase Console

In your notification payload, include:

```json
{
  "notification": {
    "title": "Image Notification",
    "body": "Check out this image!"
  },
  "android": {
    "notification": {
      "imageUrl": "https://example.com/image.jpg"
    }
  },
  "data": {
    "image": "https://example.com/image.jpg"
  }
}
```

#### From Your Backend

```dart
// Example: Sending notification with image from backend
final message = RemoteMessage(
  notification: RemoteNotification(
    title: 'Image Notification',
    body: 'Check out this image!',
    android: AndroidNotification(
      imageUrl: 'https://example.com/image.jpg',
    ),
  ),
  data: {
    'image': 'https://example.com/image.jpg',
  },
);

FirebaseNotificationManager.showNotification(message);
```

### Image Detection Priority

The package checks for images in this order:

1. Platform-specific `imageUrl` (Android/iOS)
2. Data payload keys: `image`, `imageUrl`, `image_url`, `picture`, `photo`
3. Automatic format detection from magic bytes

---

## ⚙️ Configuration Options

All available configuration options:

```dart
NotificationConfig(
  // Android Channel Settings
  defaultChannelId: 'default_channel',
  defaultChannelName: 'Default Channel',
  defaultChannelDescription: 'Default notification channel',
  imageChannelDescription: 'Notifications with images',
  defaultIcon: '@mipmap/ic_launcher',
  
  // iOS Settings
  attachmentIdentifier: 'image',
  
  // Error Dialog Settings
  errorTitle: 'Error',
  errorMessage: 'An error occurred while requesting notification permissions.',
  settingsMessage: 'Please open notification settings to enable notifications manually.',
  cancelButton: 'Cancel',
  openSettingsButton: 'Open Settings',
  
  // Image Processing Settings
  minBase64Length: 100,
  supportedImageExtensions: ['jpg', 'jpeg', 'png', 'gif'],
  dataPayloadImageKeys: ['image', 'imageUrl', 'image_url', 'picture', 'photo'],
)
```

---

## 🔧 Advanced Usage

### Custom Error Handling

```dart
await FirebaseNotificationManager.initialize(
  onPermissionError: (context, error) {
    // Show custom error dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Permission Required'),
        content: Text('Please enable notifications in settings'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              AppSettings.openAppSettings();
              Navigator.pop(context);
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  },
);
```

### Context Provider

If you need custom context for error dialogs:

```dart
await FirebaseNotificationManager.initialize(
  contextProvider: () {
    // Return your navigation context
    return NavigationService.currentContext;
  },
);
```

### Custom Dio Instance

For custom network configurations:

```dart
import 'package:dio/dio.dart';

final customDio = Dio(
  BaseOptions(
    connectTimeout: Duration(seconds: 30),
    receiveTimeout: Duration(seconds: 30),
  ),
);

await FirebaseNotificationManager.initialize(
  dio: customDio,
);
```

---

## 🧪 Testing

### Create Test Notification

```dart
// Create a test notification
await FirebaseNotificationManager.createTestNotification();
```

### Manual Testing

1. Send a test notification from Firebase Console
2. Check if notification appears
3. Tap notification to verify navigation
4. Test in foreground, background, and terminated states

---

## 📚 API Reference

### FirebaseNotificationManager

#### Methods

- `initialize()` - Initialize the notification service
- `showNotification(RemoteMessage)` - Show a notification
- `cancelNotification(RemoteMessage)` - Cancel a specific notification
- `cancelAllNotifications()` - Cancel all notifications
- `getToken()` - Get FCM token
- `subscribeToTopic(String)` - Subscribe to a topic
- `unsubscribeFromTopic(String)` - Unsubscribe from a topic
- `deleteToken()` - Delete FCM token
- `createTestNotification()` - Create a test notification

#### Properties

- `isInitialized` - Check if service is initialized

---

## 🐛 Troubleshooting

### Notifications Not Appearing

1. ✅ Check if Firebase is initialized
2. ✅ Verify `google-services.json` is in `android/app/`
3. ✅ Verify `GoogleService-Info.plist` is in `ios/Runner/`
4. ✅ Check notification permissions are granted
5. ✅ Test with a simple notification first

### Images Not Displaying

1. ✅ Check image URL is accessible
2. ✅ Verify image format is supported
3. ✅ Check network permissions
4. ✅ For iOS, ensure proper file extension

### Navigation Not Working

1. ✅ Ensure context is available
2. ✅ Use `onNotificationTapMessage` callback
3. ✅ Add delays for terminated app state
4. ✅ Check navigation routes exist

---

## 📦 Version Control & Forking

### Using This Package

#### Option 1: Use Main Repository (Recommended) ⭐

```yaml
dependencies:
  firebase_notification_service:
    git:
      url: https://github.com/amratef503092/firebase_notification_package.git
      ref: main
```

#### Option 2: Fork and Customize

1. Fork this repository
2. Make your custom changes
3. Use your fork:

```yaml
dependencies:
  firebase_notification_service:
    git:
      url: https://github.com/amratef503092/firebase_notification_package.git
      ref: main
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for more details.

---

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 Support

- 📧 **Issues**: [GitHub Issues](https://github.com/amratef503092/firebase_notification_package/issues)
- 📖 **Documentation**: See [CONTRIBUTING.md](CONTRIBUTING.md)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/amratef503092/firebase_notification_package/discussions)

---

**Made with ❤️ for Flutter developers**
