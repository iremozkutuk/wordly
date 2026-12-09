import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../words/domain/word.dart';
import '../../learning/presentation/learning_controller.dart';
import '../domain/practice_session.dart';

final practiceProvider = NotifierProvider.autoDispose
    .family<PracticeController, PracticeState, String>(PracticeController.new);

class PracticeState {
  const PracticeState(this.session, {this.saving = false, this.error});
  final PracticeSession session;
  final bool saving;
  final String? error;
}

class PracticeController extends Notifier<PracticeState> {
  PracticeController(this.ids);
  final String ids;
  final _random = Random();

  List<Word> get _catalog {
    final learning = ref.read(learningProvider).asData?.value;
    if (learning == null) {
      throw const AppException(
        'Öğrenme verileri henüz hazır değil. / Learning data is not ready.',
      );
    }
    return learning.words;
  }

  @override
  PracticeState build() {
    final catalog = _catalog;
    final selected = ids.split(',').toSet();
    return PracticeState(
      PracticeSession(
        deck: ids.isEmpty
            ? catalog
            : catalog.where((w) => selected.contains(w.id)).toList(),
      ),
    );
  }

  Future<void> classify(bool knowsWord) async {
    if (state.saving || state.session.currentWord == null) {
      return;
    }
    final session = state.session;
    state = PracticeState(session, saving: true);
    try {
      if (knowsWord) {
        await ref
            .read(learningProvider.notifier)
            .learn(session.currentWord!.id);
      }
      if (ref.mounted) {
        state = PracticeState(session.classify(knowsWord));
      }
    } catch (_) {
      if (ref.mounted) {
        state = PracticeState(session, error: 'save');
      }
    }
  }

  void startQuiz() {
    if (state.saving) {
      return;
    }
    try {
      state = PracticeState(state.session.startQuiz(_catalog, _random));
    } catch (_) {
      state = PracticeState(state.session, error: 'options');
    }
  }

  Future<void> answer(String value) async {
    final session = state.session;
    final question = session.question;
    if (state.saving ||
        question == null ||
        session.selectedAnswer != null ||
        !question.options.contains(value)) {
      return;
    }
    state = PracticeState(session, saving: true);
    try {
      if (value == question.word.turkish) {
        await ref.read(learningProvider.notifier).learn(question.word.id);
      }
      if (ref.mounted) {
        state = PracticeState(session.answer(value));
      }
    } catch (_) {
      if (ref.mounted) {
        state = PracticeState(session, error: 'save');
      }
    }
  }

  void nextQuestion() {
    if (!state.saving) {
      state = PracticeState(state.session.nextQuestion());
    }
  }

  void restart() {
    if (!state.saving) {
      state = PracticeState(PracticeSession(deck: state.session.deck));
    }
  }
}
