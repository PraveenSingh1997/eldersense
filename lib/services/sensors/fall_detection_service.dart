import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';
import 'package:eldersense/core/utils/sensor_utils.dart';

class FallDetectionService {
  FallDetectionService({Stream<UserAccelerometerEvent>? stream})
      : _accelStream = stream ?? userAccelerometerEventStream();

  final Stream<UserAccelerometerEvent> _accelStream;

  final _controller = StreamController<DateTime>.broadcast();
  StreamSubscription<UserAccelerometerEvent>? _sub;

  DateTime? _lastFreeFall;

  Stream<DateTime> get onFall => _controller.stream;

  void start() {
    stop();
    _sub = _accelStream.listen(_handleSample, onError: (Object e, StackTrace st) {
      log.w('Accelerometer error', error: e, stackTrace: st);
    });
    log.i('Fall detection started');
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _lastFreeFall = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }

  void _handleSample(UserAccelerometerEvent e) {
    final magnitude = e.magnitude;

    if (magnitude < AppConstants.freeFallThreshold) {
      _lastFreeFall = DateTime.now();
      return;
    }

    if (magnitude > AppConstants.fallImpactThreshold && _lastFreeFall != null) {
      final elapsed = DateTime.now().difference(_lastFreeFall!).inMilliseconds;
      if (elapsed <= AppConstants.fallWindowMs) {
        log.w('Fall detected: |a|=$magnitude after ${elapsed}ms free-fall');
        if (!_controller.isClosed) _controller.add(DateTime.now());
        _lastFreeFall = null;
      }
    }
  }
}
