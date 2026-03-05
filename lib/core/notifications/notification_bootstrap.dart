

/// Call after app start (when user logged in) or after login/signup.
/// Registers FCM token with Laravel for push notifications.
// Future<void> registerFcmTokenIfLoggedIn() async {
//   try {
//     final token = locator<UnifiedLocalStorageServiceImpl>().getToken();
//     if (token == null || token.isEmpty) return;

//     final fcmToken = await FcmService().getToken();
//     if (fcmToken == null || fcmToken.isEmpty) return;

//     await locator<NotificationService>().registerFcmToken(fcmToken); 
//   } catch (e) {
//     log('registerFcmTokenIfLoggedIn: $e');
//   }
// }

// /// Initialize FCM. Call early in main().
// Future<void> initializePushNotifications() async {
//   try {
//     await FcmService().initialize();
//   } catch (e) {
//     log('initializePushNotifications: $e');
//   }
// }

// ! registerFcmTokenIfLoggedIn() is calling this function in NotificationService
// i will uncomment it later
    // ! for Notification sound i will enable it later  Buyer Chat Provider
        // SoundService().playChatTone();
     //!  I comment !!!!!!!!!!!!!!!!Register FCM token for push notifications i will enable it later
      // registerFcmTokenIfLoggedIn();

      // I commented this out because it was not working!!!!!!!!!!!!!!!!Initialize push notifications
      // initializePushNotifications();

      // I commented this out because it was not working!!!!!!!!!!!!!!!!Register FCM token for push notifications
      // registerFcmTokenIfLoggedIn();

      // I commented this out because it was not working!!!!!!!!!!!!!!!!Initialize push notifications
      // initializePushNotifications();