// import 'dart:developer';

// import 'package:audioplayers/audioplayers.dart';

// /// Service to play notification and chat tones.
// /// Add assets/sounds/notification.mp3 and assets/sounds/chat_message.mp3
// /// for custom tones. Falls back silently if files are missing.
// class SoundService {
//   static final SoundService _instance = SoundService._();
//   factory SoundService() => _instance;

//   SoundService._() {
//     _player.setReleaseMode(ReleaseMode.stop);
//   }

//   final AudioPlayer _player = AudioPlayer();

//   static const String _notificationSound = 'sounds/notification.mp3';
//   static const String _chatSound = 'sounds/notification.mp3';

//   /// Play notification tone (orders, visits, etc.)
//   Future<void> playNotificationTone() async {
//     await _play(_notificationSound);
//   }

//   /// Play chat message tone
//   Future<void> playChatTone() async {
//     await _play(_chatSound);
//   }

//   Future<void> _play(String assetPath) async {
//     try {
//       await _player.stop();
//       await _player.play(AssetSource(assetPath));
//     } catch (e) {
//       log(
//         'SoundService: Could not play $assetPath ($e). Add the file to assets/sounds/',
//       );
//     }
//   }

//   void dispose() {
//     _player.dispose();
//   }
// }
