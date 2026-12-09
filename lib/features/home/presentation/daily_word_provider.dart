import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/current_day_provider.dart';
import '../../learning/presentation/learning_controller.dart';
import '../../words/domain/daily_word.dart';
import '../../words/domain/word.dart';

final dailyWordProvider = Provider<AsyncValue<Word>>((ref) {
  final day = ref.watch(currentDayProvider);
  return ref
      .watch(learningProvider)
      .whenData(
        (learning) =>
            const DailyWord().select(learning.words, learning.level, day),
      );
});
