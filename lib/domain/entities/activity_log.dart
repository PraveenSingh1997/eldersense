import 'package:equatable/equatable.dart';

/// Kinds of activity events recorded for the family dashboard.
enum ActivityKind { motion, idle, wake, sleep, heartbeat }

/// A single activity / presence sample.
///
/// The app records rolling motion + heartbeat samples so the family app can
/// show "last active" timestamps and inactivity history.
class ActivityLog extends Equatable {
  const ActivityLog({
    required this.id,
    required this.userId,
    required this.kind,
    required this.timestamp,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final ActivityKind kind;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  @override
  List<Object?> get props => [id, userId, kind, timestamp, metadata];
}
