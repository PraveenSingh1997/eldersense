import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';

class VoiceTriggerService {
  VoiceTriggerService({stt.SpeechToText? speech})
      : _speech = speech ?? stt.SpeechToText();

  final stt.SpeechToText _speech;
  final _controller = StreamController<String>.broadcast();

  bool _enabled = false;
  Timer? _restartTimer;

  Stream<String> get onSosPhrase => _controller.stream;

  Future<bool> enable() async {
    final ok = await _speech.initialize(
      onStatus: _onStatus,
      onError: (e) => log.w('STT error: ${e.errorMsg}'),
    );
    if (!ok) {
      log.w('Speech recognition unavailable on this device');
      return false;
    }
    _enabled = true;
    _startListening();
    return true;
  }

  Future<void> disable() async {
    _enabled = false;
    _restartTimer?.cancel();
    _restartTimer = null;
    await _speech.stop();
  }

  Future<void> dispose() async {
    await disable();
    await _controller.close();
  }

  void _startListening() {
    if (!_enabled || _controller.isClosed) return;
    _speech.listen(
      onResult: (res) {
        final text = res.recognizedWords.toLowerCase();
        if (text.isEmpty || _controller.isClosed) return;
        final matched = AppConstants.sosPhrases.firstWhere(
          text.contains,
          orElse: () => '',
        );
        if (matched.isNotEmpty) {
          log.w('Voice SOS phrase matched: "$matched"');
          _controller.add(matched);
        }
      },
      listenFor: const Duration(minutes: 2),
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: stt.ListenMode.confirmation,
      ),
    );
  }

  void _onStatus(String status) {
    log.d('STT status: $status');
    if (!_enabled) return;
    if (status == 'done' || status == 'notListening') {
      _restartTimer?.cancel();
      _restartTimer = Timer(
        const Duration(milliseconds: 500),
        _startListening,
      );
    }
  }
}
