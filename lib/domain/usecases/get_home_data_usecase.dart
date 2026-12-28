import 'package:word_mate/common/constants.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/entities/today_activity.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/repositories/home_repository.dart';

class HomeData {
  final String nickname;
  final String? avatarPath;
  final int dailyGoal;
  final int todayLearnedCount;
  final int learnedWords;
  final int dayStreak;
  final int totalWordsSaved;
  final List<Map<String, dynamic>> dueForReviewWords;
  final int dueForReviewCount;
  final int newWordsToday;
  final int laterNewWords;
  final List<Map<String, dynamic>> topics;
  final TodayActivity activity;

  HomeData({
    required this.nickname,
    this.avatarPath,
    required this.dailyGoal,
    required this.todayLearnedCount,
    required this.learnedWords,
    required this.dayStreak,
    required this.totalWordsSaved,
    required this.dueForReviewWords,
    required this.dueForReviewCount,
    required this.newWordsToday,
    required this.laterNewWords,
    required this.topics,
    required this.activity,
  });
}

class GetHomeDataUseCase {
  final HomeRepository _homeRepository;
  final AppSettingsRepository _settingsRepository;

  GetHomeDataUseCase(this._homeRepository, this._settingsRepository);

  Future<HomeData> call() async {
    final results = await Future.wait([
      _settingsRepository.getNickname(),
      _settingsRepository.getAvatar(),
      _settingsRepository.getDailyGoal(),
      _homeRepository.getLearnedWordsCount(),
      _homeRepository.getDayStreak(),
      _homeRepository.getTotalWordsSaved(),
      _homeRepository.getDueForReviewWords(),
      _homeRepository.getTopics(),
      _homeRepository.getDueForReviewCount(),
      _homeRepository.getNewWordQuota(),
      _homeRepository.getTodayActivity(),
    ]);

    final quota = results[9] as NewWordQuota;
    return HomeData(
      nickname: (results[0] as String?) ?? '',
      avatarPath: results[1] as String?,
      dailyGoal: (results[2] as int?) ?? Constants.defaultDailyGoal,
      todayLearnedCount: quota.startedToday,
      learnedWords: results[3] as int,
      dayStreak: results[4] as int,
      totalWordsSaved: results[5] as int,
      dueForReviewWords: results[6] as List<Map<String, dynamic>>,
      topics: results[7] as List<Map<String, dynamic>>,
      dueForReviewCount: results[8] as int,
      newWordsToday: quota.today,
      laterNewWords: quota.later,
      activity: results[10] as TodayActivity,
    );
  }
}
