# Push Notifications & Chat Tones – Complete Setup

## Overview

This app supports:
1. **Push notifications** (orders, visits, etc.) via Firebase Cloud Messaging (FCM)
2. **Chat message tones** when the buyer receives new messages from the seller
3. **Notification tones** for general notifications

---

## Step 1: Firebase Setup (Required for push)

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing
3. Add an **Android** app with package name: `com.example.wood_service`
4. Download `google-services.json` and place in `android/app/`

### 1.2 Configure FlutterFire

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (creates firebase_options.dart, checks google-services.json)
flutterfire configure
```

### 1.3 iOS (if you support iOS)

- Add the iOS app in Firebase Console
- Download `GoogleService-Info.plist` → `ios/Runner/`
- Enable Push Notifications capability in Xcode

---

## Step 2: Sound Files (Optional but recommended)

Add these files to `assets/sounds/`:

- `notification.mp3` – push notification tone
- `chat_message.mp3` – new chat message tone

You can use short (~1 sec) free sounds from [freesound.org](https://freesound.org/).  
The app runs without them but won’t play custom sounds.

---

## Step 3: Laravel Backend – FCM Token & Push

### 3.1 Store FCM tokens

Create an API endpoint: `POST /api/fcm-token`

**Request:**
```json
{
  "device_token": "FCM_DEVICE_TOKEN_HERE"
}
```

**Headers:** `Authorization: Bearer <user_token>`

**Example (Laravel):**

```php
// routes/api.php
Route::middleware('auth:sanctum')->post('/fcm-token', [FcmTokenController::class, 'store']);

// app/Http/Controllers/FcmTokenController.php
public function store(Request $request)
{
    $request->validate(['device_token' => 'required|string']);
    
    $user = $request->user();
    $user->update(['fcm_device_token' => $request->device_token]);
    // Or use a separate user_device_tokens table for multiple devices
    
    return response()->json(['success' => true]);
}
```

### 3.2 Send push notifications

When creating a notification (new order, visit request, chat message), send FCM:

```php
// Use laravel-notification-channels/fcm or kreait/firebase-php
use LaravelFCM\Message\OptionsBuilder;
use LaravelFCM\Message\PayloadDataBuilder;
use LaravelFCM\Message\PayloadNotificationBuilder;
use FCM;

$notificationBuilder = new PayloadNotificationBuilder('New Order');
$notificationBuilder->setBody('You have a new order #123');

$dataBuilder = new PayloadDataBuilder();
$dataBuilder->addData(['type' => 'order', 'orderId' => '123']);

$option = (new OptionsBuilder())->build();
$notification = $notificationBuilder->build();
$data = $dataBuilder->build();

FCM::sendTo($deviceToken, $option, $notification, $data);
```

For chat: use `type: 'chat'` so the app plays the chat tone.

---

## Step 4: What’s Already Implemented in Flutter

| Feature | Status |
|--------|--------|
| FCM init | Done |
| FCM token registration (POST /fcm-token) | Done |
| Local notifications when app in foreground | Done |
| Notification & chat sound service | Done |
| Chat polling (every 5 sec) + tone on new message | Done |
| Login/Register → register FCM token | Done |

---

## Troubleshooting

- **Build fails:** Ensure `google-services.json` is in `android/app/` and run `flutterfire configure`
- **No push when app closed:** Laravel must send via FCM; the token must be stored and used
- **No chat tone:** Add `chat_message.mp3` to `assets/sounds/` and ensure polling is running (chat screen open)
