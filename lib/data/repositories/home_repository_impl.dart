import 'package:word_mate/data/data_sources/local/home_dao.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/entities/today_activity.dart';
import 'package:word_mate/domain/repositories/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeDao _dao;

  HomeRepositoryImpl(this._dao);

  @override
  Future<int> getLearnedWordsCount() => _dao.getLearnedWordsCount();

  @override
  Future<int> getDayStreak() => _dao.getDayStreak();

  @override
  Future<int> getTotalWordsSaved() => _dao.getTotalWordsSaved();

  @override
  Future<List<Map<String, dynamic>>> getDueForReviewWords() => _dao.getDueForReviewWords();

  @override
  Future<int> getDueForReviewCount() => _dao.getDueForReviewCount();

  @override
  Future<List<int>> getReviewTimestamps() => _dao.getReviewTimestamps();

  @override
  Future<NewWordQuota> getNewWordQuota() => _dao.getNewWordQuota();

  @override
  Future<TodayActivity> getTodayActivity() => _dao.getTodayActivity();

  @override
  Future<List<Map<String, dynamic>>> getWidgetWords(int limit) => _dao.getWidgetWords(limit);

  @override
  Future<bool> hasStudiedToday() => _dao.hasStudiedToday();

  @override
  Future<List<Map<String, dynamic>>> getTopics() => _dao.getTopics();

  @override
  Future<Map<String, dynamic>> getStatistics() => _dao.getStatistics();
}
