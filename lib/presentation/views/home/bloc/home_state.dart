import 'package:equatable/equatable.dart';
import 'package:word_mate/domain/entities/today_activity.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final String nickname;
  final String? avatarPath;
  final int dailyGoal;

  /// Số từ mới đã học lần đầu trong hôm nay.
  final int todayLearnedCount;

  /// Tổng số từ đã học ít nhất một lần.
  final int learnedWords;
  final int dayStreak;
  final int totalWordsSaved;
  final List<Map<String, dynamic>> dueForReviewWords;
  final int dueForReviewCount;

  /// Số từ mới còn được học hôm nay.
  final int newWordsToday;

  /// Số từ mới để dành cho những ngày sau vì hôm nay đã đủ.
  final int laterNewWords;
  final List<Map<String, dynamic>> topics;
  final TodayActivity activity;

  const HomeState({
    this.status = HomeStatus.initial,
    this.nickname = '',
    this.avatarPath,
    this.dailyGoal = 10,
    this.todayLearnedCount = 0,
    this.learnedWords = 0,
    this.dayStreak = 0,
    this.totalWordsSaved = 0,
    this.dueForReviewWords = const [],
    this.dueForReviewCount = 0,
    this.newWordsToday = 0,
    this.laterNewWords = 0,
    this.topics = const [],
    this.activity = const TodayActivity(),
  });

  /// Từ đã học đến hạn ôn, không gồm từ mới.
  int get dueLearnedCount => dueForReviewCount - newWordsToday;

  HomeState copyWith({
    HomeStatus? status,
    String? nickname,
    String? avatarPath,
    int? dailyGoal,
    int? todayLearnedCount,
    int? learnedWords,
    int? dayStreak,
    int? totalWordsSaved,
    List<Map<String, dynamic>>? dueForReviewWords,
    int? dueForReviewCount,
    int? newWordsToday,
    int? laterNewWords,
    List<Map<String, dynamic>>? topics,
    TodayActivity? activity,
  }) {
    return HomeState(
      status: status ?? this.status,
      nickname: nickname ?? this.nickname,
      avatarPath: avatarPath ?? this.avatarPath,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      todayLearnedCount: todayLearnedCount ?? this.todayLearnedCount,
      learnedWords: learnedWords ?? this.learnedWords,
      dayStreak: dayStreak ?? this.dayStreak,
      totalWordsSaved: totalWordsSaved ?? this.totalWordsSaved,
      dueForReviewWords: dueForReviewWords ?? this.dueForReviewWords,
      dueForReviewCount: dueForReviewCount ?? this.dueForReviewCount,
      newWordsToday: newWordsToday ?? this.newWordsToday,
      laterNewWords: laterNewWords ?? this.laterNewWords,
      topics: topics ?? this.topics,
      activity: activity ?? this.activity,
    );
  }

  @override
  List<Object?> get props => [
        status,
        nickname,
        avatarPath,
        dailyGoal,
        todayLearnedCount,
        learnedWords,
        dayStreak,
        totalWordsSaved,
        dueForReviewWords,
        dueForReviewCount,
        newWordsToday,
        laterNewWords,
        topics,
        activity,
      ];
}
