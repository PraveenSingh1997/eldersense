import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/emergency_alert.dart';
import '../../domain/repositories/alert_repository.dart';
import '../models/emergency_alert_model.dart';

/// Writes alerts to Firestore. A Cloud Function (server-side) listens to the
/// `alerts` collection and is responsible for fanning out FCM pushes and SMS
/// to family contacts — this repo intentionally does not push directly so we
/// keep delivery concerns out of the client.
class FirestoreAlertRepository implements AlertRepository {
  FirestoreAlertRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(AppConstants.alertsCollection);

  @override
  Future<EmergencyAlert> raiseAlert(EmergencyAlert alert) async {
    final ref = _col.doc(alert.id);
    await ref.set({
      ...alert.toFirestore(),
      // Always bump to "sent" when persisted so the fan-out function picks
      // it up. The UI may later transition to "acknowledged".
      'status': AlertStatus.sent.name,
      'serverCreatedAt': FieldValue.serverTimestamp(),
    });
    return alert.copyWith(status: AlertStatus.sent);
  }

  @override
  Future<void> cancelAlert(String alertId) async {
    await _col.doc(alertId).set(
      {'status': AlertStatus.cancelled.name, 'cancelledAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  @override
  Stream<List<EmergencyAlert>> watchAlerts(String userId) {
    // No orderBy — avoids requiring a composite Firestore index.
    // Sort newest-first in memory instead.
    return _col
        .where('userId', isEqualTo: userId)
        .limit(50)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(EmergencyAlertMapper.fromDoc).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
