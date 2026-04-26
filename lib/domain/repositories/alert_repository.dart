import '../entities/emergency_alert.dart';

/// Persists alerts and delivers them to family members (via FCM / Cloud
/// Functions wired server-side).
abstract class AlertRepository {
  /// Stores the alert and pushes a notification to every configured family
  /// contact.
  Future<EmergencyAlert> raiseAlert(EmergencyAlert alert);

  /// Marks an alert as cancelled (e.g. user pressed "I'm OK" during the
  /// countdown).
  Future<void> cancelAlert(String alertId);

  /// A stream of this user's alerts, newest first.
  Stream<List<EmergencyAlert>> watchAlerts(String userId);
}
