/// Global constants for ElderSense.
///
/// Tweakable thresholds, collection names, durations, etc. are kept here so
/// that product / QA can adjust behaviour without hunting through the
/// codebase.
class AppConstants {
  AppConstants._();

  // ---------- Branding ----------
  static const String appName = 'ElderSense';

  // ---------- Firestore collections ----------
  static const String usersCollection = 'users';
  static const String alertsCollection = 'alerts';
  static const String activityCollection = 'activity_logs';
  static const String contactsSubcollection = 'family_contacts';
  static const String devicesSubcollection = 'devices';
  static const String invitesCollection   = 'invites';
  static const String guardLinksCollection = 'guard_links';

  // ---------- Fall detection ----------
  /// Total acceleration magnitude (m/s^2) above which we consider an impact.
  /// Typical real-world falls show peaks in the 25–40 m/s^2 range.
  static const double fallImpactThreshold = 28.0;

  /// Free-fall window: acceleration magnitude must drop below this just
  /// before impact to qualify as a fall (rather than a hard bump).
  static const double freeFallThreshold = 3.0;

  /// Max milliseconds between free-fall and impact to count as the same event.
  static const int fallWindowMs = 1200;

  // ---------- Inactivity ----------
  /// If the device sees no motion for this long, we raise an inactivity alert.
  static const Duration inactivityTimeout = Duration(hours: 4);

  /// Soft motion delta — any step / jostle larger than this resets the timer.
  static const double motionResetDelta = 0.6;

  // ---------- Voice trigger ----------
  static const List<String> sosPhrases = <String>[
    'help me',
    'help help',
    'emergency',
    'call family',
  ];

  // ---------- SOS ----------
  /// Countdown shown after pressing SOS before the alert actually fires.
  /// Gives the user a chance to cancel accidental presses.
  static const Duration sosCancelWindow = Duration(seconds: 10);
}
