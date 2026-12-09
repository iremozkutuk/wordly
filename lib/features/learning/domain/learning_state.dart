import '../../../core/extensions/date_extensions.dart';
import '../../words/domain/word.dart';

class LearningState {
  const LearningState({
    required this.words,
    required this.settings,
    required this.favorites,
    required this.learned,
  });
  final List<Word> words;
  final Map<String, String> settings, learned;
  final Set<String> favorites;
  static const quickWordProgressKey = 'quickWordUnlockedLevel';
  int get quickWordUnlockedLevel =>
      (int.tryParse(settings[quickWordProgressKey] ?? '') ?? 1).clamp(1, 10);
  String get level => settings['level'] ?? 'A1';
  String get language => settings['language'] ?? 'tr';
  String get theme => settings['theme'] ?? 'system';
  bool get onboarded => settings['onboarded'] == 'true';
  String text(String tr, String en) => language == 'tr' ? tr : en;
  String categoryLabel(String category) {
    const names = {
      'General': 'Genel',
      'Food': 'Yiyecekler',
      'People': 'İnsanlar',
      'Feelings': 'Duygular',
      'Daily life': 'Günlük yaşam',
      'Travel': 'Seyahat',
      'Nature': 'Doğa',
      'Learning': 'Öğrenme',
    };
    return language == 'tr' ? names[category] ?? category : category;
  }

  int streak(DateTime now) {
    final dates = learned.values.toSet();
    var day = DateTime(now.year, now.month, now.day);
    if (!dates.contains(day.dateKey)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (dates.contains(day.dateKey)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }
}
