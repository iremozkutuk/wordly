import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/current_day_provider.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../learning/presentation/learning_status_view.dart';
import 'widgets/progress_widgets.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(learningProvider);
    final learning = state.asData?.value;
    if (learning == null) return LearningStatusView(state: state);
    final today = ref.watch(currentDayProvider);
    final selected = learning.words
        .where((w) => w.level == learning.level)
        .toList();
    final unlearned = selected
        .where((w) => !learning.learned.containsKey(w.id))
        .toList();
    void practice(Iterable<String> ids) => context.push(
      Uri(
        path: '/practice',
        queryParameters: {'ids': ids.join(',')},
      ).toString(),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ProgressBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              ProgressHeader(learning: learning),
              const SizedBox(height: 6),
              ProgressStreakCard(
                learning: learning,
                today: today,
                onContinue: () => practice(
                  (unlearned.isEmpty ? selected : unlearned).map((w) => w.id),
                ),
              ),
              const SizedBox(height: 16),
              ProgressLibraryCard(
                learning: learning,
                onTap: () => context.go('/words'),
              ),
              const SizedBox(height: 14),
              ...AppConstants.levels.indexed.map((entry) {
                final words = learning.words
                    .where((w) => w.level == entry.$2)
                    .toList();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProgressLevelCard(
                    key: ValueKey('progress-level-${entry.$2}'),
                    level: entry.$2,
                    colorIndex: entry.$1,
                    learned: words
                        .where((w) => learning.learned.containsKey(w.id))
                        .length,
                    total: words.length,
                    tooltip: learning.text(
                      '${entry.$2} kelimelerini çalış',
                      'Practise ${entry.$2} words',
                    ),
                    onTap: words.isEmpty
                        ? null
                        : () => practice(words.map((w) => w.id)),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
