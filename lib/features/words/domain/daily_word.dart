import '../../../core/extensions/date_extensions.dart';
import 'word.dart';

class DailyWord {
  const DailyWord();
  Word select(List<Word> words, String level, DateTime date) {
    final eligible = words.where((w) => w.level == level).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    if (eligible.isEmpty) {
      throw StateError('No words for $level');
    }
    return eligible[((date.civilDay % eligible.length) + eligible.length) %
        eligible.length];
  }
}
