import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordly/app/theme/text_styles.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';
import '../domain/vocabulary_game.dart';
import 'vocabulary_game_screen.dart';
import 'widgets/game_illustration.dart';
import 'widgets/game_level_sheet.dart';
import '../../word_hunt/presentation/word_hunt_page.dart';
import '../../word_matching/presentation/pages/word_matching_page.dart';
import '../../fill_blank/presentation/pages/fill_blank_page.dart';

class VocabularyGamesScreen extends ConsumerWidget {
  const VocabularyGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningProvider);
    final learning = state.asData?.value;
    if (learning == null) return LearningStatusView(state: state);
    final turkish = learning.language == 'tr';
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4EFFC) : const Color(0xFF25203F);
    return Scaffold(
      key: const ValueKey('vocabulary-games-screen'),
      backgroundColor: dark ? const Color(0xFF211B32) : const Color(0xFFF5F3FE),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [Color(0xFF292138), Color(0xFF1D192E)]
                : const [
                    Color(0xFFFBFAFF),
                    Color(0xFFF0EDFC),
                    Color(0xFFF8F6FF),
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 24, 14),
                      child: Row(
                        children: [
                          IconButton(
                            key: const ValueKey('close-vocabulary-games'),
                            tooltip: learning.text('Geri', 'Back'),
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.chevron_left_rounded,
                              size: 30,
                              color: ink,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              learning.text('Kelime Oyunları', 'Word Games'),
                              style: TextStyle(
                                color: ink,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.5,
                                fontFamily: AppTextStyles.pageTitle.fontFamily,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    sliver: SliverList.separated(
                      itemCount: VocabularyGame.values.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final game = VocabularyGame.values[index];
                        return Material(
                          color: dark
                              ? const Color(0xFF30283F)
                              : Colors.white.withValues(alpha: .94),
                          borderRadius: BorderRadius.circular(28),
                          child: InkWell(
                            key: ValueKey('vocabulary-game-${game.name}'),
                            borderRadius: BorderRadius.circular(28),
                            onTap: () async {
                              if (game == VocabularyGame.matching) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => WordMatchingPage(
                                      learnerLevel: learning.level,
                                      turkish: turkish,
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (game == VocabularyGame.fillBlank) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FillBlankPage(
                                      learnerLevel: learning.level,
                                      turkish: turkish,
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (game == VocabularyGame.wordHunt) {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) => WordHuntPage(
                                      words: learning.words,
                                      learnerLevel: learning.level,
                                      turkish: turkish,
                                    ),
                                  ),
                                );
                                return;
                              }
                              final level = await _chooseLevel(
                                context,
                                game,
                                turkish,
                                unlockedLevel: game == VocabularyGame.quickWord
                                    ? learning.quickWordUnlockedLevel
                                    : 10,
                              );
                              if (level == null || !context.mounted) return;
                              final controller = ref.read(
                                learningProvider.notifier,
                              );
                              final unlocksNextLevel =
                                  game == VocabularyGame.quickWord &&
                                  level == learning.quickWordUnlockedLevel &&
                                  level < 10;
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => VocabularyGameScreen(
                                    game: game,
                                    level: level,
                                    words: learning.words,
                                    learnerLevel: learning.level,
                                    turkish: turkish,
                                    onUnlockNextLevel: unlocksNextLevel
                                        ? () => controller
                                              .completeQuickWordLevel(level)
                                        : null,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 118),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  GameIllustration(game: game),
                                  const SizedBox(width: 17),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          game.title(turkish),
                                          style: TextStyle(
                                            color: ink,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            height: 1.25,
                                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          game.subtitle(turkish),
                                          style: TextStyle(
                                            color: dark
                                                ? const Color(0xFFB5AACB)
                                                : const Color(0xFF8D839F),
                                            fontSize: 14,
                                            height: 1.4,
                                            fontFamily: AppTextStyles.pageTitle.fontFamily,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: dark
                                                ? const Color(0xFF47375E)
                                                : const Color(0xFFEFEBFF),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            learning.text(
                                              '10 seviye',
                                              '10 levels',
                                            ),
                                            style: TextStyle(
                                              color: dark
                                                  ? const Color(0xFFC8B7FF)
                                                  : const Color(0xFF9686E9),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              fontFamily: AppTextStyles.pageTitle.fontFamily,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<int?> _chooseLevel(
    BuildContext context,
    VocabularyGame game,
    bool turkish, {
    required int unlockedLevel,
  }) => showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (context) => GameLevelSheet(
      game: game,
      turkish: turkish,
      unlockedLevel: unlockedLevel,
    ),
  );
}
