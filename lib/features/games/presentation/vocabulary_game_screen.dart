import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

import '../../../core/widgets/page_frame.dart';
import '../../fill_blank/presentation/widgets/fill_blank_question_view.dart';
import '../../home/data/pronunciation_service.dart';
import '../../words/domain/word.dart';
import '../domain/vocabulary_game.dart';
import 'controllers/vocabulary_game_controller.dart';
import 'widgets/vocabulary_game_question_view.dart';
import 'widgets/vocabulary_game_result_view.dart';

class VocabularyGameScreen extends StatefulWidget {
  const VocabularyGameScreen({
    super.key,
    required this.game,
    required this.level,
    required this.words,
    required this.learnerLevel,
    required this.turkish,
    this.onSpeak,
    this.onUnlockNextLevel,
  });

  final VocabularyGame game;
  final int level;
  final List<Word> words;
  final String learnerLevel;
  final bool turkish;
  final Future<void> Function(String)? onSpeak;
  final Future<void> Function()? onUnlockNextLevel;
  @override
  State<VocabularyGameScreen> createState() => _VocabularyGameScreenState();
}

class _VocabularyGameScreenState extends State<VocabularyGameScreen>
    with WidgetsBindingObserver {
  late final VocabularyGameController _controller;

  String t(String tr, String en) => widget.turkish ? tr : en;

  @override
  void initState() {
    super.initState();
    _controller = VocabularyGameController(
      createRound: () => VocabularyRound.create(
        game: widget.game,
        level: widget.level,
        words: widget.words,
        learnerLevel: widget.learnerLevel,
      ),
      onUnlockNextLevel: widget.onUnlockNextLevel,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.setAppActive(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => _buildScreen(context),
  );

  Widget _buildScreen(BuildContext context) {
    final session = _controller.session;
    final showingResults = session.isComplete && session.questionCount > 0;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF5F0FF) : const Color(0xFF28213F);
    return Scaffold(
      key: const ValueKey('vocabulary-game-session'),
      backgroundColor: widget.game == VocabularyGame.fillBlank
          ? const Color(0xFFF8F6FF)
          : dark
          ? const Color(0xFF211B32)
          : const Color(0xFFF5F2FF),
      appBar: AppBar(
        centerTitle: widget.game == VocabularyGame.fillBlank,
        leading: IconButton(
          key: const ValueKey('close-vocabulary-game'),
          tooltip: t('Geri', 'Back'),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: widget.game == VocabularyGame.fillBlank
            ? const Color(0xFF21194D)
            : ink,
        title: Text(
          widget.game.title(widget.turkish),
          style:  TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            fontFamily: AppTextStyles.pageTitle.fontFamily,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        top: false,
        child: Align(
          alignment: showingResults ? Alignment.topCenter : Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child:
                widget.game == VocabularyGame.fillBlank && !session.isComplete
                ? FillBlankQuestionView(
                    question: session.question,
                    index: session.questionIndex,
                    total: session.questionCount,
                    elapsed: session.elapsedSeconds,
                    selected: session.selectedAnswer,
                    revealed: session.revealed,
                    turkish: widget.turkish,
                    onAnswer: _controller.answer,
                    onNext: () => runAction(context, _controller.next),
                    onSpeak: () => runAction(
                      context,
                      () =>
                          (widget.onSpeak ??
                          const PronunciationService().speak)(
                            session.question.prompt.replaceAll(
                              '_____',
                              'blank',
                            ),
                          ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: showingResults
                        ? const EdgeInsets.fromLTRB(24, 8, 24, 24)
                        : const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          t('Seviye ${widget.level}', 'Level ${widget.level}'),
                          style: TextStyle(
                            color: Color(0xFF9780DB),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                          ),
                        ),
                        SizedBox(height: showingResults ? 8 : 16),
                        if (session.questionCount == 0) ...[
                          Text(
                            t(
                              'Bu oyun için uygun kelime bulunamadı.',
                              'No suitable words were found for this game.',
                            ),
                            style: TextStyle(color: ink, fontSize: 20, fontFamily: AppTextStyles.pageTitle.fontFamily),
                          ),
                          const SizedBox(height: 20),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(t('Oyunlara dön', 'Back to games')),
                          ),
                        ] else if (showingResults)
                          VocabularyGameResultView(
                            correctCount: session.correctCount,
                            questionCount: session.questionCount,
                            turkish: widget.turkish,
                            ink: ink,
                            onReplay: _controller.restart,
                            onExit: () => Navigator.of(context).pop(),
                            nextLevel: _controller.showUnlockNotice
                                ? widget.level + 1
                                : null,
                            requiredCorrectToUnlock:
                                _controller.requiredCorrectToUnlock,
                          )
                        else
                          VocabularyGameQuestionView(
                            controller: _controller,
                            turkish: widget.turkish,
                            ink: ink,
                            onNext: () => runAction(context, _controller.next),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
