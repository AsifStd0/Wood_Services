# Notification & Chat Tones – Setup Guide

## Overview

Your app uses **one auth token** in `UnifiedLocalStorageServiceImpl`. Buyer and Seller both use the same notification flow. The Laravel API returns notifications for the logged-in user based on the `Authorization: Bearer <token>` header. No changes needed for role switching – the token already identifies the user.

---

## 1. Push Notifications (with sound)

### Option A: Firebase Cloud Messaging (FCM) – Recommended

**Flow:** Laravel → FCM → Flutter app (shows notification + plays tone)

#### Flutter

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^3.8.0
  firebase_messaging: ^15.1.4
  flutter_local_notifications: ^18.0.1
  audioplayers: ^6.0.0
```

#### Laravel

Use `laravel-notification-channels/fcm` to send from Laravel when a new notification is created:

```php
// When creating notification in Laravel
Notification::send($user, new OrderNotification($order));
// FCM sends to device → Flutter receives → shows + plays sound
```

#### Custom notification tone

1. Add sound file: `assets/sounds/notification.mp3` (Android: `android/app/src/main/res/raw/notification.mp3`)
2. In `flutter_local_notifications`:

```dart
AndroidNotificationDetails(
  channelId: 'notifications',
  channelName: 'Notifications',
  sound: RawResourceAndroidNotificationSound('notification'),
  playSound: true,
)
```

---

## 2. Chat message tones

### In-app chat

When a new message arrives (e.g. via Socket.io or polling), play a sound:

```dart
import 'package:audioplayers/audioplayers.dart';

class ChatSoundService {
  static final AudioPlayer _player = AudioPlayer();
  
  static Future<void> playMessageTone() async {
    await _player.play(AssetSource('sounds/chat_message.mp3'));
  }
}
```

Call `ChatSoundService.playMessageTone()` when `BuyerChatProvider` receives a new message.

---

## 3. Current flow (already in place)

| Component       | Role     | Notes                                                   |
|----------------|----------|---------------------------------------------------------|
| NotificationService | Shared   | Uses `_storage.getToken()` – works for buyer and seller |
| SellerNotificaionScreen | Shared | Used from Buyer home and Seller home                    |
| API `/notifications` | Shared  | Returns notifications for user in JWT token             |

---

## 4. Suggested file structure

```
assets/
  sounds/
    notification.mp3   # Push notification tone
    chat_message.mp3   # Chat message tone
```

---

## 5. Steps to add FCM + sounds

1. Add Firebase to the Flutter project.
2. Add `firebase_messaging`, `flutter_local_notifications`, `audioplayers` to `pubspec.yaml`.
3. Add sound files under `assets/sounds/`.
4. Register FCM token with Laravel (store `device_token` for the user).
5. When Laravel creates a notification, send a push via FCM.
6. In the Flutter FCM handler, show the notification and play sound using `flutter_local_notifications` and `audioplayers`.

---

## 6. Laravel API requirements

- Endpoint to save FCM token: `POST /api/fcm-token` with `{ "device_token": "..." }`.
- When sending notifications, use the stored `device_token` for FCM.
- Same `/notifications` endpoint for both buyer and seller; JWT determines which notifications are returned.
