import 'dart:developer';

import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/Storage/new_storage/unified_local_storage_service_impl.dart';
import 'package:wood_service/core/notifications/fcm_service.dart';
import 'package:wood_service/views/Seller/data/services/notification_service.dart';

/// Call after app start (when user logged in) or after login/signup.
/// Registers FCM token with Laravel for push notifications.
Future<void> registerFcmTokenIfLoggedIn() async {
  try {
    final token = locator<UnifiedLocalStorageServiceImpl>().getToken();
    if (token == null || token.isEmpty) return;

    final fcmToken = await FcmService().getToken();
    if (fcmToken == null || fcmToken.isEmpty) return;

    await locator<NotificationService>().registerFcmToken(fcmToken);
  } catch (e) {
    log('registerFcmTokenIfLoggedIn: $e');
  }
}

/// Initialize FCM. Call early in main().
Future<void> initializePushNotifications() async {
  try {
    await FcmService().initialize();
  } catch (e) {
    log('initializePushNotifications: $e');
  }
}
