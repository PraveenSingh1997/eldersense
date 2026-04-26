import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eldersense/core/constants/app_constants.dart';
import 'package:eldersense/domain/entities/emergency_alert.dart';
import 'package:eldersense/domain/repositories/alert_repository.dart';
import 'package:eldersense/data/models/emergency_alert_model.dart';

class SupabaseAlertRepository implements AlertRepository {
  SupabaseAlertRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<EmergencyAlert> raiseAlert(EmergencyAlert alert) async {
    await _client.from(AppConstants.alertsCollection).upsert({
      ...alert.toJson(),
      'status': AlertStatus.sent.name,
      'server_created_at': DateTime.now().toUtc().toIso8601String(),
    });
    return alert.copyWith(status: AlertStatus.sent);
  }

  @override
  Future<void> cancelAlert(String alertId) async {
    await _client.from(AppConstants.alertsCollection).update({
      'status': AlertStatus.cancelled.name,
      'cancelled_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', alertId);
  }

  @override
  Stream<List<EmergencyAlert>> watchAlerts(String userId) {
    return _client
        .from(AppConstants.alertsCollection)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(50)
        .map((rows) => rows.map(EmergencyAlertMapper.fromRow).toList());
  }
}
