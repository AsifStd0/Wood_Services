// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';

// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:wood_service/core/notifications/sound_service.dart';

// /// Handles FCM (Firebase Cloud Messaging) and local notifications.
// /// Run `flutterfire configure` to add Firebase config files.
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   log('FCM Background: ${message.notification?.title}');
// }

// class FcmService {
//   static final FcmService _instance = FcmService._();
//   factory FcmService() => _instance;

//   FcmService._();

//   final FirebaseMessaging _fcm = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _localNotifications =
//       FlutterLocalNotificationsPlugin();
//   final SoundService _soundService = SoundService();

//   bool _initialized = false;
//   String? _lastToken;

//   bool get isInitialized => _initialized;
//   String? get lastToken => _lastToken;

//   /// Initialize Firebase and FCM. Safe to call multiple times.
//   /// Call after Firebase.initializeApp() in main().
//   Future<bool> initialize() async {
//     if (_initialized) return true;

//     try {
//       await Firebase.initializeApp();
//     } catch (e) {
//       log('FcmService: Firebase not configured ($e). Add google-services.json and run flutterfire configure.');
//       return false;
//     }

//     try {
//       // Background handler
//       FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//       // Local notifications init (for when app is in foreground)
//       const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
//       const iosSettings = DarwinInitializationSettings(
//         requestAlertPermission: true,
//         requestBadgePermission: true,
//         requestSoundPermission: true,
//       );
//       const initSettings = InitializationSettings(
//         android: androidSettings,
//         iOS: iosSettings,
//       );
//       await _localNotifications.initialize(
//         initSettings,
//         onDidReceiveNotificationResponse: _onNotificationTapped,
//       );

//       // Create notification channel (Android)
//       if (Platform.isAndroid) {
//         await _localNotifications
//             .resolvePlatformSpecificImplementation<
//                 AndroidFlutterLocalNotificationsPlugin>()
//             ?.createNotificationChannel(
//               const AndroidNotificationChannel(
//                 'notifications',
//                 'Notifications',
//                 description: 'Orders, visits, and general notifications',
//                 importance: Importance.high,
//                 playSound: true,
//                 enableVibration: true,
//               ),
//             );
//         await _localNotifications
//             .resolvePlatformSpecificImplementation<
//                 AndroidFlutterLocalNotificationsPlugin>()
//             ?.createNotificationChannel(
//               const AndroidNotificationChannel(
//                 'chat',
//                 'Chat Messages',
//                 description: 'New chat messages',
//                 importance: Importance.high,
//                 playSound: true,
//                 enableVibration: true,
//               ),
//             );
//       }

//       // Foreground message handler
//       FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
//       FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

//       // Permission
//       final settings = await _fcm.requestPermission(
//         alert: true,
//         badge: true,
//         sound: true,
//       );
//       if (settings.authorizationStatus == AuthorizationStatus.denied) {
//         log('FcmService: Notification permission denied');
//       }

//       _initialized = true;
//       log('FcmService: Initialized');
//       return true;
//     } catch (e) {
//       log('FcmService init error: $e');
//       return false;
//     }
//   }

//   /// Get FCM token and call onToken when ready
//   Future<String?> getToken() async {
//     if (!_initialized) {
//       final ok = await initialize();
//       if (!ok) return null;
//     }

//     try {
//       _lastToken = await _fcm.getToken();
//       log('FcmService: Token obtained');
//       return _lastToken;
//     } catch (e) {
//       log('FcmService getToken error: $e');
//       return null;
//     }
//   }

//   void _handleForegroundMessage(RemoteMessage message) {
//     log('FCM Foreground: ${message.notification?.title}');

//     final isChat = message.data['type'] == 'chat';
//     final title = message.notification?.title ?? 'Notification';
//     final body = message.notification?.body ?? '';

//     // Play sound
//     if (isChat) {
//       _soundService.playChatTone();
//     } else {
//       _soundService.playNotificationTone();
//     }

//     // Show local notification
//     _showLocalNotification(
//       id: message.hashCode,
//       title: title,
//       body: body,
//       payload: jsonEncode(message.data),
//       channelId: isChat ? 'chat' : 'notifications',
//     );
//   }

//   void _handleMessageOpenedApp(RemoteMessage message) {
//     log('FCM Opened: ${message.data}');
//     // Navigate based on message.data (orderId, chatId, etc.)
//     // You can use a global navigator key or event bus
//   }

//   void _onNotificationTapped(NotificationResponse response) {
//     if (response.payload != null) {
//       try {
//         final data = jsonDecode(response.payload!) as Map<String, dynamic>;
//         log('Notification tapped: $data');
//         // Navigate: use Navigator or a router
//       } catch (_) {}
//     }
//   }

//   Future<void> _showLocalNotification({
//     required int id,
//     required String title,
//     required String body,
//     String? payload,
//     required String channelId,
//   }) async {
//     final androidDetails = AndroidNotificationDetails(
//       channelId,
//       channelId == 'chat' ? 'Chat Messages' : 'Notifications',
//       channelDescription: channelId == 'chat' ? 'New chat messages' : 'App notifications',
//       importance: Importance.high,
//       priority: Priority.high,
//       playSound: true,
//     );
//     const iosDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: true,
//       presentSound: true,
//     );
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: iosDetails,
//     );

//     await _localNotifications.show(id, title, body, details, payload: payload);
//   }
// }
