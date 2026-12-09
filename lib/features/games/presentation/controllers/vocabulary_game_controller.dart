import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/vocabulary_game.dart';
import '../../domain/vocabulary_game_session.dart';

class VocabularyGameController extends ChangeNotifier {
  VocabularyGameController({
    required VocabularyRound Function() createRound,
    Future<void> Function()? onUnlockNextLevel,
  }) : _createRound = createRound,
       _unlockNextLevel = onUnlockNextLevel {
    restart();
  }

  final VocabularyRound Function() _createRound;
  final Future<void> Function()? _unlockNextLevel;

  late VocabularyGameSession _session;
  Timer? _timer;
  bool _paused = false;
  bool _savingProgress = false;
  bool _nextLevelUnlocked = false;
  bool _showUnlockNotice = false;
  bool _disposed = false;

  VocabularyGameSession get session => _session;
  bool get paused => _paused;
  bool get savingProgress => _savingProgress;
  bool get showUnlockNotice => _showUnlockNotice;
  int? get requiredCorrectToUnlock =>
      session.isComplete && _unlockNextLevel != null && !_nextLevelUnlocked
      ? session.minimumCorrectToUnlock
      : null;

  void restart() {
    _session = VocabularyGameSession(_createRound());
    _showUnlockNotice = false;
    _startQuestion();
  }

  void answer(String? answer) {
    if (paused || session.revealed || session.isComplete) return;
    _timer?.cancel();
    session.answer(answer);
    notifyListeners();
  }

  void chooseLetter(int index) {
    session.chooseLetter(index);
    notifyListeners();
  }

  void eraseLetter() {
    session.eraseLetter();
    notifyListeners();
  }

  Future<void> next() async {
    if (savingProgress || session.isComplete || !session.revealed) return;

    final unlock = _unlockNextLevel;
    if (unlock != null &&
        !_nextLevelUnlocked &&
        session.isLastQuestion &&
        session.correctCount >= session.minimumCorrectToUnlock) {
      _savingProgress = true;
      notifyListeners();
      try {
        await unlock();
      } catch (_) {
        if (!_disposed) {
          _savingProgress = false;
          notifyListeners();
        }
        rethrow;
      }
      if (_disposed) return;
      _savingProgress = false;
      _nextLevelUnlocked = true;
      _showUnlockNotice = true;
    }

    session.nextQuestion();
    _startQuestion();
  }

  void setAppActive(bool active) {
    if (session.game == VocabularyGame.fillBlank) {
      _timer?.cancel();
      _paused = !active;
      if (active) _startTimer();
    } else if (!active &&
        session.game == VocabularyGame.quickWord &&
        !session.isComplete &&
        !session.revealed) {
      _timer?.cancel();
      _paused = true;
      notifyListeners();
    }
  }

  void resume() {
    _paused = false;
    _startTimer();
    notifyListeners();
  }

  void _startQuestion() {
    _paused = false;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    final timed =
        session.game == VocabularyGame.fillBlank ||
        session.game == VocabularyGame.quickWord;
    if (!timed || paused || session.isComplete || session.revealed) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      session.tick();
      if (session.revealed) timer.cancel();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
