
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import 'providers/library_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'theme/app_theme.dart';

final FlutterLocalNotificationsPlugin localNotifications =
    FlutterLocalNotificationsPlugin();

const AndroidNotificationChannel notificationChannel =
    AndroidNotificationChannel(
  'library_notifications',
  'Library Notifications',
  description: 'Notifications for library book requests.',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> saveFcmToken(String uid) async {
  try {
    final token = await FirebaseMessaging.instance.getToken();

    if (token != null && token.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        'fcmToken': token,
      }, SetOptions(merge: true));

      debugPrint('FCM token saved for user: $uid');
    }
  } catch (error) {
    debugPrint('Could not save FCM token: $error');
  }
}

void listenForTokenChanges() {
  FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user != null) {
      saveFcmToken(user.uid);
    }
  });

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'fcmToken': newToken,
        }, SetOptions(merge: true));

        debugPrint('FCM token refreshed.');
      } catch (error) {
        debugPrint('Could not update FCM token: $error');
      }
    }
  });
}

Future<void> initializeNotifications() async {
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  const androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const initializationSettings =
      InitializationSettings(android: androidSettings);

  await localNotifications.initialize(
    settings: initializationSettings,
  );

  await localNotifications
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(notificationChannel);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notification = message.notification;

    if (notification != null) {
      localNotifications.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            notificationChannel.id,
            notificationChannel.name,
            channelDescription: notificationChannel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  await initializeNotifications();

  listenForTokenChanges();

  runApp(
    ChangeNotifierProvider(
      create: (_) => LibraryProvider(),
      child: const LibraryApp(),
    ),
  );
}

class LibraryApp extends StatelessWidget {
  final bool? firebaseReady;

  const LibraryApp({
    super.key,
    this.firebaseReady,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air University Library',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: firebaseReady == false
          ? const FirebaseSetupScreen()
          : const AuthGate(),
    );
  }
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_library,
                size: 60,
                color: AppColors.forest,
              ),
              const SizedBox(height: 20),
              const Text(
                'Firebase setup required',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Configure Firebase before running the application.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Run: flutterfire configure',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
