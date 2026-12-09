import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../learning/presentation/learning_status_view.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../../core/providers/current_day_provider.dart';
import 'daily_word_provider.dart';
import '../data/pronunciation_service.dart';
import 'widgets/daily_word_card.dart';
import 'widgets/home_background.dart';
import 'widgets/home_header.dart';
import 'widgets/home_stats.dart';

final pronunciationServiceProvider = Provider(
  (ref) => const PronunciationService(),
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _saving = false;
  @override
  Widget build(BuildContext context) {
    final learningState = ref.watch(learningProvider);
    final learning = learningState.asData?.value;
    if (learning == null) {
      return LearningStatusView(state: learningState);
    }
    final dailyWord = ref.watch(dailyWordProvider);
    final word = dailyWord.asData?.value;
    if (word == null) {
      return LearningStatusView(state: dailyWord);
    }
    final today = ref.watch(currentDayProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: HomeBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              HomeHeader(learning: learning, today: today),
              const SizedBox(height: 8),
              DailyWordCard(
                word: word,
                learning: learning,
                busy: _saving,
                onSpeak: () => runAction(
                  context,
                  () => ref
                      .read(pronunciationServiceProvider)
                      .speak(word.english),
                ),
                onFavorite: () => runAction(
                  context,
                  () => ref.read(learningProvider.notifier).favorite(word.id),
                ),
                onLearn: () async {
                  if (_saving) {
                    return;
                  }
                  setState(() => _saving = true);
                  await runAction(
                    context,
                    () => ref.read(learningProvider.notifier).learn(word.id),
                  );
                  if (mounted) {
                    setState(() => _saving = false);
                  }
                },
              ),
              const SizedBox(height: 18),
              HomeStats(learning: learning, today: today),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => context.push('/widget-guide'),
                style: TextButton.styleFrom(
                  foregroundColor: HomePalette.deepPurple,
                ),
                icon: const Icon(Icons.lock_outline_rounded, size: 15),
                label: Text(
                  learning.text('Widget kurulum rehberi', 'Widget setup guide'),
                  style: const TextStyle(fontSize: 12,),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
