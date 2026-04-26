import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';
import 'package:eldersense/core/utils/sensor_utils.dart';
import '../../domain/entities/activity_log.dart';
import '../../domain/repositories/activity_repository.dart';

class ActivityMonitorService {
  ActivityMonitorService({
    required ActivityRepository repository,
    required String userId,
    Stream<UserAccelerometerEvent>? stream,
  })  : _repository = repository,
        _userId = userId,
        _accelStream = stream ?? userAccelerometerEventStream();

  final ActivityRepository _repository;
  final String _userId;
  final Stream<UserAccelerometerEvent> _accelStream;

  final _uuid = const Uuid();
  final _inactivityController = StreamController<DateTime>.broadcast();

  StreamSubscription<UserAccelerometerEvent>? _sub;
  Timer? _inactivityTimer;
  DateTime _lastMotion = DateTime.now();

  Stream<DateTime> get onInactivity => _inactivityController.stream;
  DateTime get lastMotion => _lastMotion;

  void start() {
    stop();
    _resetInactivityTimer();
    _sub = _accelStream.listen(_handle, onError: (Object e, StackTrace st) {
      log.w('Activity sensor error', error: e, stackTrace: st);
    });
    log.i('Activity monitor started');
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  Future<void> dispose() async {
    stop();
    await _inactivityController.close();
  }

  void _handle(UserAccelerometerEvent e) {
    final delta = e.magnitude;
    if (delta < AppConstants.motionResetDelta) return;

    final now = DateTime.now();
    if (now.difference(_lastMotion).inSeconds >= 60) {
      _repository.record(ActivityLog(
        id: _uuid.v4(),
        userId: _userId,
        kind: ActivityKind.motion,
        timestamp: now,
        metadata: {'magnitude': delta.toStringAsFixed(2)},
      ));
    }
    _lastMotion = now;
    _resetInactivityTimer();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(AppConstants.inactivityTimeout, () {
      log.w('Inactivity threshold reached');
      if (!_inactivityController.isClosed) {
        _inactivityController.add(DateTime.now());
      }
    });
  }
}
