import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eldersense/core/utils/logger.dart';

/// Handles FCM token registration + foreground notification rendering.
/// Token is persisted in Supabase `user_devices` table.
class FcmService {
  FcmService({
    FirebaseMessaging? messaging,
    SupabaseClient? client,
    FlutterLocalNotificationsPlugin? local,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _client = client ?? Supabase.instance.client,
        _local = local ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final SupabaseClient _client;
  final FlutterLocalNotificationsPlugin _local;

  Future<void> initialize({required String userId}) async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    final token = await _messaging.getToken();
    if (token != null) {
      await _persistToken(userId, token);
    }
    _messaging.onTokenRefresh.listen((t) => _persistToken(userId, t));

    FirebaseMessaging.onMessage.listen(_showLocal);
  }

  Future<void> _persistToken(String userId, String token) async {
    log.i('Registering FCM token for user $userId');
    try {
      await _client.from('user_devices').upsert({
        'user_id': userId,
        'token': token,
        'platform': _platform(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      log.w('FCM token persist failed: $e');
    }
  }

  Future<void> _showLocal(RemoteMessage msg) async {
    final notif = msg.notification;
    if (notif == null) return;
    await _local.show(
      msg.hashCode,
      notif.title,
      notif.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'eldersense_alerts',
          'ElderSense Alerts',
          channelDescription: 'Emergency and activity alerts',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  static String _platform() {
    try {
      return const String.fromEnvironment('FLUTTER_TARGET', defaultValue: 'android');
    } catch (_) {
      return 'unknown';
    }
  }
}
