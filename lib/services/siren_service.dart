import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'communication_service.dart';

class SirenService {
  final AudioPlayer _player = AudioPlayer();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

  static const int _notificationId = 1001;
  static const String _channelId = 'safeassist_siren_active_v2';
  bool _notificationsInitialized = false;

  Future<void> _ensureNotificationsInitialized() async {
    if (_notificationsInitialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _notifications.initialize(
      const InitializationSettings(android: androidInit),
      onDidReceiveNotificationResponse: (_) => stopSiren(),
    );
    _notificationsInitialized = true;
  }

  Future<ActionResult> startSiren() async {
    if (isPlaying.value) return const ActionSuccess();
    try {
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          androidAudioAttributes: AndroidAudioAttributes(
            usage: AndroidAudioUsage.alarm,
            contentType: AndroidAudioContentType.sonification,
          ),
          androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        ),
      );

      await _player.setAsset('assets/audio/emergency_siren.wav');
      await _player.setLoopMode(LoopMode.one);
      _player.play();
      isPlaying.value = true;
      await _showOngoingNotification();
      return const ActionSuccess();
    } catch (_) {
      await stopSiren();
      return const ActionError(
        'Siren audio cannot play on this device. Check speaker volume or audio permissions.',
      );
    }
  }

  Future<void> stopSiren() async {
    try {
      await _player.stop();
    } catch (_) {}
    isPlaying.value = false;
    try {
      await _notifications.cancel(_notificationId);
    } catch (_) {}
  }

  Future<void> _showOngoingNotification() async {
    try {
      await _ensureNotificationsInitialized();
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        'Emergency Siren',
        channelDescription:
            'Keeps the SafeAssist emergency siren playing while using Messages.',
        importance: Importance.defaultImportance,
        priority: Priority.high,
        ongoing: true,
        autoCancel: false,
        playSound: false,
        category: AndroidNotificationCategory.alarm,
      );
      await _notifications.show(
        _notificationId,
        'SafeAssist Emergency Siren Playing',
        'Tap here to return to SafeAssist and stop the siren.',
        const NotificationDetails(android: androidDetails),
      );
    } catch (_) {
      // Ignore notification failure if Android 13+ notification permission was declined.
    }
  }

  Future<void> dispose() async {
    await stopSiren();
    await _player.dispose();
    isPlaying.dispose();
  }
}