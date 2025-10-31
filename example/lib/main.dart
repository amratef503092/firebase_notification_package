import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notification_service/firebase_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Super simple initialization - no dependency injection needed!
  await FirebaseNotificationManager.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Notification Service Example',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _token;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await FirebaseNotificationManager.getToken();
    setState(() {
      _token = token;
      _isInitialized = FirebaseNotificationManager.isInitialized;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Example')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isInitialized)
              const Text('✅ Notifications initialized!')
            else
              const Text('⏳ Initializing...'),
            const SizedBox(height: 20),
            if (_token != null)
              Column(
                children: [
                  const Text('Firebase Token:'),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SelectableText(
                      _token!,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Use anywhere - no DI needed!
                FirebaseNotificationManager.createTestNotification();
              },
              child: const Text('Test Notification'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadToken,
              child: const Text('Refresh Token'),
            ),
          ],
        ),
      ),
    );
  }
}
