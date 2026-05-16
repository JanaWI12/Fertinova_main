// pubspec.yaml — أضيف الـ dependencies دي:
// flutter_local_notifications: ^17.0.0
// audioplayers: ^6.0.0
//
// assets/sounds/ — أضيف الملفات دي:
//   safe.mp3 | moderate.mp3 | dangerous.mp3

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../domain/entities/stream_message_entity.dart';
import '../../../domain/entities/alert_level.dart';

class AlertNotificationService {
  static final AlertNotificationService _instance =
      AlertNotificationService._internal();
  factory AlertNotificationService() => _instance;
  AlertNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audio = AudioPlayer();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _notifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _initialized = true;
  }

  Future<void> showAlertNotification(StreamMessageEntity message) async {
    if (!message.isAlert || message.alertLevel == null) return;
    await _playSound(message.alertLevel!);
    await _showNotification(message);
  }

  Future<void> showStreamNotification(StreamMessageEntity message) async {
    await _showRegularNotification(message);
  }

  Future<void> _showRegularNotification(StreamMessageEntity message) async {
    final android = AndroidNotificationDetails(
      'stream_messages',
      'Stream Messages',
      channelDescription: 'Notifications for new stream messages',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _notifications.show(
      message.id,
      'New Message',
      message.content,
      NotificationDetails(android: android, iOS: ios),
    );
  }

  Future<void> _playSound(AlertLevel level) async {
    final file = switch (level) {
      AlertLevel.safe => 'sounds/safe_sound.mp3',
      AlertLevel.moderate => 'sounds/moderate.mp3',
      AlertLevel.dangerous => 'sounds/dangerous.mp3',
    };
    try {
      await _audio.stop();
      await _audio.play(AssetSource(file));
    } catch (_) {}
  }

  Future<void> _showNotification(StreamMessageEntity message) async {
    final (
      title,
      colorHex,
      channelId,
      channelName,
    ) = switch (message.alertLevel!) {
      AlertLevel.safe => ('✅ Safe', 0xFF4CAF50, 'safe_ch', 'Safe Alerts'),
      AlertLevel.moderate => (
        '⚠️ Moderate',
        0xFFFF9800,
        'moderate_ch',
        'Moderate Alerts',
      ),
      AlertLevel.dangerous => (
        '🚨 Dangerous',
        0xFFF44336,
        'dangerous_ch',
        'Dangerous Alerts',
      ),
    };

    final android = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.max,
      priority: Priority.high,
      color: Color(colorHex),
      playSound: false,
      enableVibration: message.alertLevel == AlertLevel.dangerous,
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
    );

    await _notifications.show(
      message.id,
      'Stream Analysis — $title',
      message.content,
      NotificationDetails(android: android, iOS: ios),
    );
  }

  void dispose() => _audio.dispose();
}
