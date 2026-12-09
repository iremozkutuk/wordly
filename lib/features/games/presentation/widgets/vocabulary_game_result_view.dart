import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

class VocabularyGameResultView extends StatelessWidget {
  const VocabularyGameResultView({
    super.key,
    required this.correctCount,
    required this.questionCount,
    required this.turkish,
    required this.ink,
    required this.onReplay,
    required this.onExit,
    this.nextLevel,
    this.requiredCorrectToUnlock,
  });

  final int correctCount;
  final int questionCount;
  final bool turkish;
  final Color ink;
  final VoidCallback onReplay;
  final VoidCallback onExit;
  final int? nextLevel;
  final int? requiredCorrectToUnlock;

  @override
  Widget build(BuildContext context) {
    String t(String tr, String en) => turkish ? tr : en;

    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark ? const Color(0xFFCBB6FF) : const Color(0xFF5D37BA);
    final outline = dark ? const Color(0xFF584774) : const Color(0xFFDFD2F8);
    final scoreSurface = dark ? const Color(0xFF2A203D) : Colors.white;
    final unlockInk = dark ? const Color(0xFFABE9C9) : const Color(0xFF176049);
    final score = questionCount == 0 ? 0.0 : correctCount / questionCount;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0xFF463167), Color(0xFF302540)]
                  : const [Color(0xFFF0E4FF), Color(0xFFFAF5FF)],
            ),
            border: Border.all(color: outline),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: dark
                          ? const [Color(0xFF73543B), Color(0xFF4C3650)]
                          : const [Color(0xFFFFF6CB), Color(0xFFFFE5A9)],
                    ),
                  ),
                  child: Icon(
                    Icons.emoji_events_rounded,
                    size: 39,
                    color: dark
                        ? const Color(0xFFFFD67A)
                        : const Color(0xFF855000),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  t('Tur tamamlandı!', 'Round complete!'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink,
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.6,
                    height: 1.15,
                    fontFamily: AppTextStyles.pageTitle.fontFamily,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scoreSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$correctCount / $questionCount',
                            style: TextStyle(
                              color: accent,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                            ),
                          ),
                          TextSpan(text: t(' doğru', ' correct')),
                        ],
                      ),
                      key: const ValueKey('game-score'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppTextStyles.pageTitle.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: score,
                        minHeight: 8,
                        color: accent,
                        backgroundColor: outline,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (nextLevel != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF254139) : const Color(0xFFE5F7EE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_open_rounded, color: unlockInk, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t(
                      'Seviye $nextLevel açıldı!',
                      'Level $nextLevel unlocked!',
                    ),
                    style: TextStyle(
                      color: unlockInk,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppTextStyles.pageTitle.fontFamily,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else if (requiredCorrectToUnlock != null) ...[
          const SizedBox(height: 12),
          Text(
            t(
              'Sonraki seviyeyi açmak için en az $requiredCorrectToUnlock doğru cevap gerekiyor.',
              'Answer at least $requiredCorrectToUnlock correctly to unlock the next level.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontWeight: FontWeight.w600, fontFamily: AppTextStyles.pageTitle.fontFamily),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onReplay,
          style: FilledButton.styleFrom(
            backgroundColor: dark
                ? const Color(0xFFCBB6FF)
                : const Color(0xFF653BC6),
            foregroundColor: dark ? const Color(0xFF251541) : Colors.white,
            minimumSize: const Size.fromHeight(52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: buttonShape,
          ),
          icon: const Icon(Icons.replay_rounded, size: 20),
          label: Text(
            t('Tekrar oyna', 'Play again'),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onExit,
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            side: BorderSide(color: outline),
            shape: buttonShape,
          ),
          child: Text(
            t('Oyunlara dön', 'Back to games'),
            textAlign: TextAlign.center,
            style: TextStyle(
             fontFamily: AppTextStyles.pageTitle.fontFamily,
             
          ),
        ),
    )],
    );
  }
}
