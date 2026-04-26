import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/emergency_alert.dart';
import '../../providers/service_providers.dart';

/// UI-facing state for the SOS countdown screen.
class SosState {
  SosState({
    required this.remaining,
    required this.cancelled,
    this.dispatched,
    this.error,
  });

  factory SosState.initial() => SosState(
        remaining: AppConstants.sosCancelWindow,
        cancelled: false,
      );

  final Duration remaining;
  final bool cancelled;
  final EmergencyAlert? dispatched;
  final Object? error;

  bool get isCountingDown =>
      !cancelled && dispatched == null && error == null && remaining.inSeconds > 0;

  SosState copyWith({
    Duration? remaining,
    bool? cancelled,
    EmergencyAlert? dispatched,
    Object? error,
  }) {
    return SosState(
      remaining: remaining ?? this.remaining,
      cancelled: cancelled ?? this.cancelled,
      dispatched: dispatched ?? this.dispatched,
      error: error ?? this.error,
    );
  }
}

class SosController extends StateNotifier<SosState> {
  SosController(this._ref, this._userId) : super(SosState.initial()) {
    _startCountdown();
  }

  final Ref _ref;
  final String _userId;

  Timer? _ticker;

  void _startCountdown() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) async {
      final next = state.remaining - const Duration(seconds: 1);
      if (state.cancelled) {
        t.cancel();
        return;
      }
      if (next.inSeconds <= 0) {
        t.cancel();
        await _fire();
        return;
      }
      state = state.copyWith(remaining: next);
    });
  }

  /// Short-circuit the countdown and send now.
  Future<void> sendNow() async {
    _ticker?.cancel();
    await _fire();
  }

  Future<void> _fire() async {
    try {
      final coord = _ref.read(emergencyCoordinatorProvider(_userId));
      final alert = await coord.triggerSos();
      state = state.copyWith(dispatched: alert);
    } catch (e) {
      state = state.copyWith(error: e);
    }
  }

  void cancel() {
    _ticker?.cancel();
    state = state.copyWith(cancelled: true);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

/// Scoped per-user-id so re-entering the screen always starts a fresh
/// countdown.
final sosControllerProvider =
    StateNotifierProvider.autoDispose.family<SosController, SosState, String>(
  (ref, userId) => SosController(ref, userId),
);
