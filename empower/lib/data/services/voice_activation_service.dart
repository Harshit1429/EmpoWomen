import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:logger/logger.dart';
import 'package:empower/core/constants/app_constants.dart';

class VoiceActivationService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final Logger _logger = Logger();
  bool _isListening = false;
  List<String> triggerPhrases = AppConstants.defaultVoiceTriggerPhrases;

  Future<bool> init() async {
    return _speech.initialize(
      onError: (e) => _logger.e('Speech error: $e'),
      onStatus: (s) => _logger.i('Speech status: $s'),
    );
  }

  Future<void> startListening({required void Function() onTriggerPhraseHeard}) async {
    if (_isListening) return;
    final available = await init();
    if (!available) {
      _logger.w('Speech recognition unavailable on this device.');
      return;
    }
    _isListening = true;
    await _speech.listen(
      onResult: (result) {
        final heard = result.recognizedWords.toLowerCase();
        for (final phrase in triggerPhrases) {
          if (heard.contains(phrase.toLowerCase())) {
            onTriggerPhraseHeard();
            break;
          }
        }
      },
      listenFor: const Duration(hours: 1),
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(partialResults: true, listenMode: stt.ListenMode.confirmation),
    );
  }

  Future<void> restartIfNeeded({required void Function() onTriggerPhraseHeard}) async {
    if (!_speech.isListening && _isListening) {
      await startListening(onTriggerPhraseHeard: onTriggerPhraseHeard);
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    await _speech.stop();
  }

  bool get isListening => _isListening;
}
