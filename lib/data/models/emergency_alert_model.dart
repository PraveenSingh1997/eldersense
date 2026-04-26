import 'package:eldersense/domain/entities/emergency_alert.dart';

extension EmergencyAlertMapper on EmergencyAlert {
  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'type': type.name,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (note != null) 'note': note,
        if (acknowledgedBy != null) 'acknowledged_by': acknowledgedBy,
      };

  static EmergencyAlert fromRow(Map<String, dynamic> row) {
    return EmergencyAlert(
      id: row['id'] as String,
      userId: row['user_id'] as String? ?? '',
      type: _parseType(row['type'] as String?),
      status: _parseStatus(row['status'] as String?),
      createdAt: _parseDate(row['created_at']) ?? DateTime.now(),
      latitude: (row['latitude'] as num?)?.toDouble(),
      longitude: (row['longitude'] as num?)?.toDouble(),
      note: row['note'] as String?,
      acknowledgedBy: row['acknowledged_by'] as String?,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static AlertType _parseType(String? raw) {
    return AlertType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AlertType.sosButton,
    );
  }

  static AlertStatus _parseStatus(String? raw) {
    return AlertStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AlertStatus.pending,
    );
  }
}
