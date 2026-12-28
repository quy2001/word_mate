import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/entities/today_activity.dart';

abstract class HomeRepository {
  Future<int> getLearnedWordsCount();
  Future<int> getDayStreak();
  Future<int> getTotalWordsSaved();
  Future<List<Map<String, dynamic>>> getDueForReviewWords();
  Future<int> getDueForReviewCount();
  Future<List<int>> getReviewTimestamps();
  Future<NewWordQuota> getNewWordQuota();
  Future<TodayActivity> getTodayActivity();
  Future<List<Map<String, dynamic>>> getWidgetWords(int limit);
  Future<bool> hasStudiedToday();
  Future<List<Map<String, dynamic>>> getTopics();
  Future<Map<String, dynamic>> getStatistics();
}
