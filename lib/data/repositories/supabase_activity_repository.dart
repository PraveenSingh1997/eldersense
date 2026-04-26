import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:eldersense/core/constants/app_constants.dart';
import 'package:eldersense/domain/entities/activity_log.dart';
import 'package:eldersense/domain/repositories/activity_repository.dart';
import 'package:eldersense/data/models/activity_log_model.dart';

class SupabaseActivityRepository implements ActivityRepository {
  SupabaseActivityRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<void> record(ActivityLog log) async {
    await _client.from(AppConstants.activityCollection).upsert(log.toJson());
  }

  @override
  Stream<List<ActivityLog>> watchRecent(String userId, {int limit = 100}) {
    return _client
        .from(AppConstants.activityCollection)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('recorded_at', ascending: false)
        .limit(limit)
        .map((rows) => rows.map(ActivityLogMapper.fromRow).toList());
  }

  @override
  Future<DateTime?> lastMotionAt(String userId) async {
    final rows = await _client
        .from(AppConstants.activityCollection)
        .select()
        .eq('user_id', userId)
        .eq('kind', ActivityKind.motion.name)
        .order('recorded_at', ascending: false)
        .limit(1);
    if (rows.isEmpty) return null;
    return ActivityLogMapper.fromRow(rows.first).timestamp;
  }
}
