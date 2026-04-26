import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/emergency_alert.dart';
import '../../providers/service_providers.dart';
import 'auth_viewmodel.dart';

/// Stream of the current user's recent alerts.
final recentAlertsProvider =
    StreamProvider.autoDispose<List<EmergencyAlert>>((ref) {
  final user = ref.watch(authViewModelProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  return ref.watch(alertRepositoryProvider).watchAlerts(user.id);
});

/// Side-effect provider: starts the [EmergencyCoordinator] for the signed-in
/// user and keeps it alive for the rest of the session.
final coordinatorBootstrapProvider = FutureProvider.autoDispose<void>((ref) async {
  final user = ref.watch(authViewModelProvider).valueOrNull;
  if (user == null) return;
  await ref.watch(emergencyCoordinatorProvider(user.id)).start();
});
