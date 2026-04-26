import 'package:equatable/equatable.dart';

/// Why an alert was raised.
enum AlertType { sosButton, voiceTrigger, fallDetected, inactivity }

/// Lifecycle of an alert.
enum AlertStatus { pending, sent, acknowledged, cancelled }

/// A single emergency event produced by the Elderly App.
class EmergencyAlert extends Equatable {
  const EmergencyAlert({
    required this.id,
    required this.userId,
    required this.type,
    required this.createdAt,
    this.status = AlertStatus.pending,
    this.latitude,
    this.longitude,
    this.note,
    this.acknowledgedBy,
  });

  final String id;
  final String userId;
  final AlertType type;
  final AlertStatus status;
  final DateTime createdAt;
  final double? latitude;
  final double? longitude;
  final String? note;
  final String? acknowledgedBy;

  bool get hasLocation => latitude != null && longitude != null;

  EmergencyAlert copyWith({
    AlertStatus? status,
    double? latitude,
    double? longitude,
    String? note,
    String? acknowledgedBy,
  }) {
    return EmergencyAlert(
      id: id,
      userId: userId,
      type: type,
      createdAt: createdAt,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      note: note ?? this.note,
      acknowledgedBy: acknowledgedBy ?? this.acknowledgedBy,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        status,
        createdAt,
        latitude,
        longitude,
        note,
        acknowledgedBy,
      ];
}
