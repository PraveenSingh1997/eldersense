import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/repositories/activity_repository.dart';
import '../models/activity_log_model.dart';

class FirestoreActivityRepository implements ActivityRepository {
  FirestoreActivityRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.activityCollection);

  @override
  Future<void> record(ActivityLog log) async {
    await _col.doc(log.id).set(log.toFirestore());
  }

  @override
  Stream<List<ActivityLog>> watchRecent(String userId, {int limit = 100}) {
    return _col
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(ActivityLogMapper.fromDoc).toList());
  }

  @override
  Future<DateTime?> lastMotionAt(String userId) async {
    final snap = await _col
        .where('userId', isEqualTo: userId)
        .where('kind', isEqualTo: ActivityKind.motion.name)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return ActivityLogMapper.fromDoc(snap.docs.first).timestamp;
  }
}
