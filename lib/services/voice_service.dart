import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Text to speech and speech recognition.
abstract class VoiceService {
  Future<void> speak(String text);

  Future<void> stop();

  /// Listens once. Null when nothing was heard, or the microphone is not
  /// available or not allowed.
  Future<String?> listen();
}

class DeviceVoiceService implements VoiceService {
  final _speaker = FlutterTts();
  final _recogniser = SpeechToText();
  Completer<String?>? _listening;
  String _heard = '';

  @override
  Future<void> speak(String text) async {
    // Voice is an extra: a phone without a speech engine can still play.
    try {
      await _speaker.stop();
      await _speaker.speak(text);
    } catch (error) {
      debugPrint('Reading aloud failed: $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speaker.stop();
      await _recogniser.cancel();
    } catch (error) {
      debugPrint('Stopping voice failed: $error');
    }
    _finish();
  }

  @override
  Future<String?> listen() async {
    await stop();
    try {
      // Asks for the microphone the first time.
      final ready = await _recogniser.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _finish();
        },
        onError: (_) => _finish(),
      );
      if (!ready) return null;
      final listening = _listening = Completer<String?>();
      _heard = '';
      await _recogniser.listen(
        onResult: (result) {
          _heard = result.recognizedWords;
          if (result.finalResult) _finish();
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 6),
          pauseFor: const Duration(seconds: 3),
        ),
      );
      return await listening.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () => null,
      );
    } catch (error) {
      debugPrint('Listening failed: $error');
      return null;
    }
  }

  void _finish() {
    final listening = _listening;
    if (listening == null || listening.isCompleted) return;
    listening.complete(_heard.isEmpty ? null : _heard);
  }
}
