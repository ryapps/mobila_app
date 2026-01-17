import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      return;
    }
    await _tts.setLanguage('id-ID');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  Future<bool> requestMicPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<bool> startListening({
    required void Function(String) onResult,
    void Function(String)? onError,
  }) async {
    await init();
    final granted = await requestMicPermission();
    if (!granted) {
      onError?.call('Izin mikrofon ditolak');
      return false;
    }

    final available = await _speech.initialize(
      onError: (error) => onError?.call(error.errorMsg),
    );
    if (!available) {
      onError?.call('Speech-to-text tidak tersedia');
      return false;
    }

    await _speech.listen(
      localeId: 'id_ID',
      listenMode: stt.ListenMode.confirmation,
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        }
      },
    );

    return true;
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  Future<void> speak(String text) async {
    await init();
    await _tts.stop();
    await _tts.speak(text);
  }
}
