// lib/voice_assistant/voice_service.dart

import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  // Callbacks
  Function(String text, bool isFinal)? onTranscript;
  Function()? onListeningStarted;
  Function()? onListeningStopped;
  Function()? onSpeakingStarted;
  Function()? onSpeakingFinished;

  Future<bool> initialize() async {
    _isInitialized = await _stt.initialize(
      onError: (error) => print('STT Error: $error'),
    );

    await _tts.setSharedInstance(true);
    _tts.setStartHandler(() => onSpeakingStarted?.call());
    _tts.setCompletionHandler(() => onSpeakingFinished?.call());

    return _isInitialized;
  }

  Future<void> startListening(String localeId) async {
    if (!_isInitialized) await initialize();

    await _stt.listen(
      localeId: localeId,
      onResult: (result) {
        onTranscript?.call(
          result.recognizedWords,
          result.finalResult,
        );
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
      ),
    );
    onListeningStarted?.call();
  }

  Future<void> stopListening() async {
    await _stt.stop();
    onListeningStopped?.call();
  }

  Future<void> speak(String text, String langCode) async {
    await _tts.stop();
    await _tts.setLanguage(langCode);
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  bool get isListening => _stt.isListening;

  Future<void> dispose() async {
    await _stt.stop();
    await _tts.stop();
  }
}
