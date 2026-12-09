import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

final voiceInputProvider = Provider((ref) {
  final service = VoiceInputService();
  ref.onDispose(service.cancel);
  return service;
});

/// One recognizer per app; callbacks belong only to the active listening session.
class VoiceInputService {
  final SpeechToText _speech = SpeechToText();
  void Function(String)? _onText;
  void Function()? _onStatus, _onError;
  int _generation = 0;
  bool _active = false;
  bool get listening => _active && _speech.isListening;

  Future<void> start({
    required void Function(String) onText,
    required void Function() onStatus,
    required void Function() onError,
    void Function(double)? onSoundLevel,
  }) async {
    final generation = ++_generation;
    _onText = onText;
    _onStatus = onStatus;
    _onError = onError;
    final ready = await _speech.initialize(
      options: [SpeechToText.androidNoBluetooth],
      onStatus: (status) {
        if (status == 'notListening' || status == 'done') _active = false;
        _onStatus?.call();
      },
      onError: (_) {
        _active = false;
        _onError?.call();
        _onStatus?.call();
      },
    );
    if (generation != _generation) return;
    if (!ready) throw StateError('Speech recognition unavailable');
    final locales = await _speech.locales();
    if (generation != _generation) return;
    final english = locales
        .where((locale) => locale.localeId.toLowerCase().startsWith('en'))
        .toList();
    if (english.isEmpty) {
      throw StateError('English speech recognition unavailable');
    }
    final preferred = english
        .where((locale) => locale.localeId.replaceAll('-', '_') == 'en_US')
        .firstOrNull;
    _active = true;
    await _speech.listen(
      onResult: (result) {
        if (generation == _generation) _onText?.call(result.recognizedWords);
      },
      onSoundLevelChange: (level) {
        if (generation == _generation) onSoundLevel?.call(level);
      },
      listenOptions: SpeechListenOptions(
        localeId: (preferred ?? english.first).localeId,
        onDevice: true,
        partialResults: true,
        listenMode: ListenMode.dictation,
        cancelOnError: true,
        autoPunctuation: true,
      ),
    );
    if (generation != _generation) {
      await _speech.cancel();
      return;
    }
    _onStatus?.call();
  }

  Future<void> stop() async {
    _active = false;
    if (_speech.isListening) await _speech.stop();
    _onStatus?.call();
  }

  void cancel() {
    _generation++;
    _active = false;
    _onText = null;
    _onStatus = null;
    _onError = null;
    if (_speech.isListening) {
      unawaited(_speech.cancel().catchError((Object _) {}));
    }
  }
}
