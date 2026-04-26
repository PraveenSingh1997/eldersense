import 'package:eldersense/domain/entities/activity_log.dart';

extension ActivityLogMapper on ActivityLog {
  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'kind': kind.name,
        'recorded_at': timestamp.toIso8601String(),
        'metadata': metadata,
      };

  static ActivityLog fromRow(Map<String, dynamic> row) {
    return ActivityLog(
      id: row['id'] as String,
      userId: row['user_id'] as String? ?? '',
      kind: ActivityKind.values.firstWhere(
        (e) => e.name == row['kind'],
        orElse: () => ActivityKind.heartbeat,
      ),
      timestamp: _parseDate(row['recorded_at']) ?? DateTime.now(),
      metadata: Map<String, dynamic>.from(row['metadata'] as Map? ?? const {}),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
