import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _speech;
  bool _isInitialized = false;

  VoiceService({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  bool get isListening => _speech.isListening;

  Future<bool> _ensureInitialized() async {
    if (_isInitialized) return true;
    _isInitialized = await _speech.initialize(
      onError: (_) {},
      onStatus: (_) {},
    );
    return _isInitialized;
  }

  /// Abre a escuta de voz por alguns segundos e devolve o texto reconhecido (ou null).
  Future<String?> ouvirComando({
    Duration listenFor = const Duration(seconds: 5),
    Duration pauseFor = const Duration(seconds: 2),
  }) async {
    final available = await _ensureInitialized();
    if (!available) return null;

    if (_speech.isListening) {
      await _speech.stop();
    }

    String? recognizedText;

    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: 'pt_BR',
        listenFor: listenFor,
        pauseFor: pauseFor,
        cancelOnError: true,
        partialResults: false,
      ),
      onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          recognizedText = result.recognizedWords.trim();
        }
      },
    );

    // Aguarda o tempo máximo de escuta ou até o microfone parar sozinho
    final stopwatch = Stopwatch()..start();
    while (_speech.isListening && stopwatch.elapsed < listenFor + const Duration(seconds: 1)) {
      await Future.delayed(const Duration(milliseconds: 150));
    }

    if (_speech.isListening) {
      await _speech.stop();
    }

    return recognizedText;
  }

  Future<void> pararEscuta() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }
}