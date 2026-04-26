import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/logger.dart';
import '../../domain/entities/emergency_alert.dart';
import '../../domain/repositories/alert_repository.dart';
import '../location/location_service.dart';
import '../sensors/activity_monitor_service.dart';
import '../sensors/fall_detection_service.dart';
import '../voice/voice_trigger_service.dart';

/// Central nervous system of the Elderly App.
///
/// Owns the sensor / voice / inactivity streams and converts each into an
/// [EmergencyAlert] via [AlertRepository]. A single instance exists per
/// signed-in session; it's started on login and disposed on logout.
class EmergencyCoordinator {
  EmergencyCoordinator({
    required this.userId,
    required this.alertRepository,
    required this.fallDetection,
    required this.activityMonitor,
    required this.voiceTrigger,
    required this.locationService,
    FlutterTts? tts,
  }) : _tts = tts ?? FlutterTts();

  final String userId;
  final AlertRepository alertRepository;
  final FallDetectionService fallDetection;
  final ActivityMonitorService activityMonitor;
  final VoiceTriggerService voiceTrigger;
  final LocationService locationService;
  final FlutterTts _tts;

  final _uuid = const Uuid();
  final _alerts = StreamController<EmergencyAlert>.broadcast();
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Alerts that actually got raised (after any cancel window).
  Stream<EmergencyAlert> get alerts => _alerts.stream;

  Future<void> start() async {
    fallDetection.start();
    activityMonitor.start();
    await voiceTrigger.enable();

    _subs
      ..add(fallDetection.onFall.listen((_) => _raise(AlertType.fallDetected)))
      ..add(activityMonitor.onInactivity
          .listen((_) => _raise(AlertType.inactivity)))
      ..add(voiceTrigger.onSosPhrase
          .listen((phrase) => _raise(AlertType.voiceTrigger, note: phrase)));
  }

  /// Manually triggered by the SOS button.
  Future<EmergencyAlert> triggerSos({String? note}) {
    return _raise(AlertType.sosButton, note: note);
  }

  Future<EmergencyAlert> _raise(AlertType type, {String? note}) async {
    final position = await locationService.currentPosition();
    final alert = EmergencyAlert(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      createdAt: DateTime.now(),
      latitude: position?.latitude,
      longitude: position?.longitude,
      note: note,
    );

    log.w('Raising alert: $type');
    _speakConfirmation(type);

    try {
      final saved = await alertRepository.raiseAlert(alert);
      _alerts.add(saved);
      return saved;
    } catch (e, st) {
      log.e('Failed to persist alert', error: e, stackTrace: st);
      rethrow;
    }
  }

  Future<void> _speakConfirmation(AlertType type) async {
    final message = switch (type) {
      AlertType.sosButton => 'Help is on the way. Stay calm.',
      AlertType.voiceTrigger => 'I heard you. Contacting your family now.',
      AlertType.fallDetected =>
        'A fall was detected. Contacting your family. Press cancel if you are okay.',
      AlertType.inactivity =>
        'No movement detected for a while. Checking in with your family.',
    };
    try {
      await _tts.setSpeechRate(0.45);
      await _tts.speak(message);
    } catch (_) {/* TTS is best-effort */}
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await fallDetection.dispose();
    await activityMonitor.dispose();
    await voiceTrigger.dispose();
    await _alerts.close();
  }
}
