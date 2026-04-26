import 'package:eldersense/domain/entities/emergency_alert.dart';
import 'package:eldersense/providers/service_providers.dart';
import 'package:eldersense/services/invite/invite_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Watched senior ────────────────────────────────────────────────────────────

/// Null = senior mode. Non-null = guard mode watching that seniorId.
final watchedSeniorIdProvider = StateProvider<String?>((ref) => null);

/// On first load, restore persisted guard link from SharedPreferences.
final guardLinkRestoreProvider = FutureProvider<void>((ref) async {
  final saved = await InviteService.loadLinkedSeniorId();
  if (saved != null) {
    ref.read(watchedSeniorIdProvider.notifier).state = saved;
  }
});

// ── Live alert stream ─────────────────────────────────────────────────────────

final guardAlertsProvider =
    StreamProvider.autoDispose<List<EmergencyAlert>>((ref) {
  final seniorId = ref.watch(watchedSeniorIdProvider);
  if (seniorId == null) return const Stream.empty();
  return ref.watch(alertRepositoryProvider).watchAlerts(seniorId);
});

// ── Local notification ────────────────────────────────────────────────────────

final _localNotif = FlutterLocalNotificationsPlugin();
bool _notifInitialised = false;

Future<void> ensureNotifInit() async {
  if (_notifInitialised) return;
  await _localNotif.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );
  _notifInitialised = true;
}

Future<void> fireGuardNotification(EmergencyAlert alert) async {
  await ensureNotifInit();
  final title = switch (alert.type) {
    AlertType.sosButton    => '🚨 SOS Button Pressed',
    AlertType.fallDetected => '⚠️ Fall Detected',
    AlertType.voiceTrigger => '🔊 Voice SOS Triggered',
    AlertType.inactivity   => '😴 Inactivity Alert',
  };
  await _localNotif.show(
    alert.id.hashCode,
    title,
    'Your family member needs help — tap to respond',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'eldersense_guard',
        'Guard Alerts',
        channelDescription: 'SOS alerts for family guards',
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    ),
  );
}
