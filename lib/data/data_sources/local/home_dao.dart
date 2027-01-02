import 'package:sqflite/sqflite.dart';
import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/due_words_query.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/entities/today_activity.dart';

class HomeDao {
  final AppDatabase _appDatabase;

  HomeDao(this._appDatabase);

  /// Tính chuỗi ngày liên tục có học (ôn tập, thêm từ hoặc đặt câu).
  /// Hôm nay chưa học thì chuỗi vẫn giữ nguyên tới hết ngày.
  Future<int> getDayStreak() async {
    final db = await _appDatabase.database;
    final now = DateTime.now();
    DateTime day(int daysAgo) => DateTime(now.year, now.month, now.day - daysAgo);

    // Từ thường được thêm theo đợt: gộp theo 15 phút (múi giờ nào cũng chia hết)
    // thì chỉ còn vài mốc phải đổi sang ngày
    final added = await db.rawQuery('''
      SELECT created_at / 900 AS slot FROM Cards WHERE created_at BETWEEN 0 AND ?1
      UNION
      SELECT created_at / 900 FROM Sentences WHERE created_at BETWEEN 0 AND ?1
    ''', [day(-1).millisecondsSinceEpoch ~/ 1000]);
    final addedDays = {
      for (final slot in added.map((row) => row['slot']).whereType<int>())
        if (DateTime.fromMillisecondsSinceEpoch(slot * 900000) case final at) DateTime(at.year, at.month, at.day),
    };

    // Lịch sử ôn dài dần theo năm tháng nên chỉ dò ngược tới chỗ chuỗi bị ngắt
    const step = 30;
    var streak = 0;
    for (var from = 0;; from += step) {
      final row = (await db.rawQuery(
        'SELECT ${[
          for (var i = 0; i < step; i++)
            'EXISTS(SELECT 1 FROM ReviewHistory WHERE review_ts >= ? AND review_ts < ?) AS d$i'
        ].join(', ')}',
        [
          for (var i = from; i < from + step; i++) ...[
            day(i).millisecondsSinceEpoch ~/ 1000,
            day(i - 1).millisecondsSinceEpoch ~/ 1000,
          ],
        ],
      )).single;
      for (var i = 0; i < step; i++) {
        final isActive = row['d$i'] == 1 || addedDays.contains(day(from + i));
        if (isActive) {
          streak++;
        } else if (from + i > 0) {
          return streak;
        }
      }
    }
  }

  /// Thời điểm đến hạn của các từ đã học ít nhất một lần
  Future<List<int>> getReviewTimestamps() async {
    final db = await _appDatabase.database;
    final rows = await db.query('Cards', columns: ['next_review_ts'], where: DueWordsQuery.isLearned);
    return [for (final r in rows) r['next_review_ts'] as int? ?? 0];
  }

  /// Hôm nay đã thêm từ, ôn tập hoặc đặt câu chưa
  Future<bool> hasStudiedToday() async {
    final db = await _appDatabase.database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 1000;
    final result = await db.rawQuery('''
      SELECT EXISTS(SELECT 1 FROM Cards WHERE created_at >= ?)
        OR EXISTS(SELECT 1 FROM ReviewHistory WHERE review_ts >= ?)
        OR EXISTS(SELECT 1 FROM Sentences WHERE created_at >= ?)
    ''', [start, start, start]);
    return Sqflite.firstIntValue(result) == 1;
  }

  /// Đếm tổng số Cards
  Future<int> getTotalWordsSaved() async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM Cards');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Số từ đã học ít nhất một lần, dù khi đó nhớ hay quên
  Future<int> getLearnedWordsCount() async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM Cards WHERE interval_days > 0');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Đếm toàn bộ từ cần ôn hôm nay
  Future<int> getDueForReviewCount() async => DueWordsQuery.count(await _appDatabase.database);

  /// Vài từ cần ôn đầu tiên, để hiện trên trang chủ
  Future<List<Map<String, dynamic>>> getDueForReviewWords() async =>
      DueWordsQuery.list(await _appDatabase.database, limit: 10);

  Future<NewWordQuota> getNewWordQuota() async => DueWordsQuery.quota(await _appDatabase.database);

  /// Từ cho widget ngoài màn hình chính: từ đang học còn yếu nhất trước, rồi tới
  /// từ mới thêm.
  Future<List<Map<String, dynamic>>> getWidgetWords(int limit) async {
    final db = await _appDatabase.database;
    return db.query(
      'Cards',
      where: 'is_archived = 0',
      orderBy: 'interval_days > 0 DESC, interval_days, created_at DESC, card_id',
      limit: limit,
    );
  }

  Future<TodayActivity> getTodayActivity() async {
    final db = await _appDatabase.database;
    final now = DateTime.now();
    int dayStart(int offset) =>
        DateTime(now.year, now.month, now.day + offset).millisecondsSinceEpoch ~/ 1000;
    final today = dayStart(0);

    // Từ ôn hôm nay mà lại đến hạn thì vẫn là việc cần làm, không tính là xong
    const done = '''
      FROM Cards C JOIN (
        SELECT card_id, MAX(review_ts) AS last_ts FROM ReviewHistory
        WHERE review_ts >= ? GROUP BY card_id
      ) R ON R.card_id = C.card_id
      WHERE C.is_archived = 0 AND C.interval_days > 0 AND C.next_review_ts > ?
    ''';
    final args = [today, now.millisecondsSinceEpoch ~/ 1000];
    final doneWords =
        await db.rawQuery('SELECT C.* $done ORDER BY R.last_ts DESC, C.card_id DESC LIMIT 10', args);
    final doneCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) $done', args));

    final counts = (await db.rawQuery('''
      SELECT
        (SELECT COUNT(*) FROM Cards WHERE created_at >= ?) AS added,
        (SELECT COUNT(*) FROM ReviewHistory) AS total
    ''', [today])).single;

    final reviews = await db.query('ReviewHistory',
        columns: ['review_ts'], where: 'review_ts >= ?', whereArgs: [dayStart(-6)]);
    final week = [
      for (var i = -6; i <= 0; i++)
        (
          day: DateTime(now.year, now.month, now.day + i),
          count: reviews.where((r) {
            final ts = r['review_ts'] as int;
            return ts >= dayStart(i) && ts < dayStart(i + 1);
          }).length,
        ),
    ];

    return TodayActivity(
      doneWords: doneWords,
      doneCount: doneCount ?? 0,
      addedCount: counts['added'] as int,
      reviewsToday: week.last.count,
      totalReviews: counts['total'] as int,
      week: week,
    );
  }

  /// Lấy danh sách Topics
  Future<List<Map<String, dynamic>>> getTopics() async {
    final db = await _appDatabase.database;
    final topics = await db.query('Topics', orderBy: 'created_at DESC');
    return [
      ...topics,
      {
        'topic_id': -1,
        'name': 'Khác',
        'color_hex': '#5B657A',
        'is_default': 1,
        'created_at': 0,
      }
    ];
  }

  /// Thống kê chi tiết
  Future<Map<String, dynamic>> getStatistics() async {
    final db = await _appDatabase.database;

    final totalResult = await db.rawQuery('SELECT COUNT(*) FROM Cards WHERE is_archived = 0');
    final totalWords = Sqflite.firstIntValue(totalResult) ?? 0;

    final masteredResult = await db.rawQuery('SELECT COUNT(*) FROM Cards WHERE streak >= 3 AND is_archived = 0');
    final masteredWords = Sqflite.firstIntValue(masteredResult) ?? 0;

    final learningResult = await db.rawQuery('SELECT COUNT(*) FROM Cards WHERE streak < 3 AND is_archived = 0');
    final learningWords = Sqflite.firstIntValue(learningResult) ?? 0;

    final dueWords = await getDueForReviewCount();

    final totalReviewsResult = await db.rawQuery('SELECT COUNT(*) FROM ReviewHistory');
    final totalReviews = Sqflite.firstIntValue(totalReviewsResult) ?? 0;

    double accuracy = 0.0;
    if (totalReviews > 0) {
      final accuracyResult = await db.rawQuery('SELECT AVG(CASE WHEN rating >= 3 THEN 1.0 ELSE 0.0 END) * 100 FROM ReviewHistory');
      accuracy = (accuracyResult.first.values.first as num?)?.toDouble() ?? 0.0;
    }

    final now = DateTime.now();
    final List<Map<String, dynamic>> weeklyActivity = [];
    for (int i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      final start = d.millisecondsSinceEpoch ~/ 1000;
      final end = DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch ~/ 1000;

      final countResult = await db.rawQuery(
        'SELECT COUNT(*) FROM ReviewHistory WHERE review_ts >= ? AND review_ts < ?',
        [start, end],
      );
      final count = Sqflite.firstIntValue(countResult) ?? 0;
      weeklyActivity.add({
        'day': d,
        'count': count,
      });
    }

    final dayStreak = await getDayStreak();

    return {
      'totalWords': totalWords,
      'masteredWords': masteredWords,
      'learningWords': learningWords,
      'dueWords': dueWords,
      'totalReviews': totalReviews,
      'accuracy': accuracy,
      'weeklyActivity': weeklyActivity,
      'dayStreak': dayStreak,
    };
  }
}
