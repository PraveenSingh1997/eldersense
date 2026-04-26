import 'package:eldersense/data/repositories/device_auth_repository.dart';
import 'package:eldersense/data/repositories/supabase_activity_repository.dart';
import 'package:eldersense/data/repositories/supabase_alert_repository.dart';
import 'package:eldersense/domain/repositories/activity_repository.dart';
import 'package:eldersense/domain/repositories/alert_repository.dart';
import 'package:eldersense/domain/repositories/auth_repository.dart';
import 'package:eldersense/services/emergency/emergency_coordinator.dart';
import 'package:eldersense/services/firebase/fcm_service.dart';
import 'package:eldersense/services/invite/invite_service.dart';
import 'package:eldersense/services/location/location_service.dart';
import 'package:eldersense/services/sensors/activity_monitor_service.dart';
import 'package:eldersense/services/sensors/fall_detection_service.dart';
import 'package:eldersense/services/voice/voice_trigger_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (_) => DeviceAuthRepository(),
);

final alertRepositoryProvider = Provider<AlertRepository>(
  (_) => SupabaseAlertRepository(),
);

final activityRepositoryProvider = Provider<ActivityRepository>(
  (_) => SupabaseActivityRepository(),
);

final locationServiceProvider = Provider<LocationService>(
  (_) => LocationService(),
);

final fcmServiceProvider = Provider<FcmService>((_) => FcmService());

final inviteServiceProvider = Provider<InviteService>(
  (_) => InviteService(),
);

final emergencyCoordinatorProvider =
    Provider.family<EmergencyCoordinator, String>((ref, userId) {
  final coordinator = EmergencyCoordinator(
    userId: userId,
    alertRepository: ref.watch(alertRepositoryProvider),
    fallDetection: FallDetectionService(),
    activityMonitor: ActivityMonitorService(
      repository: ref.watch(activityRepositoryProvider),
      userId: userId,
    ),
    voiceTrigger: VoiceTriggerService(),
    locationService: ref.watch(locationServiceProvider),
  );
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
