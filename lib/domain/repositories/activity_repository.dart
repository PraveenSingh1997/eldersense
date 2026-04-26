import '../entities/activity_log.dart';

abstract class ActivityRepository {
  Future<void> record(ActivityLog log);

  /// Returns the most recent logs, capped at [limit].
  Stream<List<ActivityLog>> watchRecent(String userId, {int limit = 100});

  /// Last time any motion was observed. Used to surface "last active" and to
  /// drive inactivity alerts on fresh app starts.
  Future<DateTime?> lastMotionAt(String userId);
}
