import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../core/errors/app_exception.dart';

class PronunciationService {
  const PronunciationService();
  Future<void> speak(String word) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      throw const AppException(
        'Sesli telaffuz iPhone üzerinde kullanılabilir. / Pronunciation is available on iPhone.',
      );
    }
    await const MethodChannel(
      'wordly/speech',
    ).invokeMethod<void>('speak', {'text': word});
  }
}
