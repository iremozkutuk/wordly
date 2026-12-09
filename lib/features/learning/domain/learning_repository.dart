abstract interface class LearningRepository {
  Future<Map<String, String>> settings();
  Future<void> setSetting(String key, String value);
  Future<Set<String>> favorites();
  Future<Map<String, String>> learned();
  Future<void> setFavorite(String id, bool value);
  Future<void> markLearned(String id, String date);
}
