import 'package:sqflite/sqflite.dart';
import 'package:word_mate/common/constants.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';

/// Nơi duy nhất định nghĩa "từ cần ôn", dùng chung cho trang chủ, thống kê,
/// phiên ôn và nhắc học: mọi từ đã học đến hạn, cộng số từ mới của hôm nay.
class DueWordsQuery {
  DueWordsQuery._();

  // Học xong lần đầu, dù nhớ hay quên, thì interval_days luôn từ 1 trở lên.
  static const isNew = 'is_archived = 0 AND IFNULL(interval_days, 0) = 0';
  static const isLearned = 'is_archived = 0 AND interval_days > 0';

  static int get _nowTs => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  static Future<NewWordQuota> quota(Database db) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 1000;
    final row = (await db.rawQuery('''
      SELECT
        (SELECT COUNT(*) FROM Cards WHERE $isNew) AS waiting,
        (SELECT COUNT(DISTINCT card_id) FROM ReviewHistory R WHERE review_ts >= ?1 AND NOT EXISTS (
          SELECT 1 FROM ReviewHistory WHERE card_id = R.card_id AND review_ts < ?1
        )) AS started_today,
        (SELECT value FROM AppSettings WHERE key = ?2) AS goal
    ''', [startOfDay, Constants.keyDailyGoal])).single;
    return NewWordQuota(
      waiting: row['waiting'] as int,
      startedToday: row['started_today'] as int,
      perDay: int.tryParse(row['goal'] as String? ?? '') ?? Constants.defaultDailyGoal,
    );
  }

  static Future<int> count(Database db) async {
    final learned = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM Cards WHERE $isLearned AND next_review_ts <= ?',
      [_nowTs],
    ));
    return (learned ?? 0) + (await quota(db)).today;
  }

  /// Từ đã học trước, rồi tới từ mới (thêm gần nhất trước, giữ thứ tự trong file
  /// đã nhập). [extraNew] là số từ mới học thêm ngoài giới hạn hôm nay.
  static Future<List<Map<String, dynamic>>> list(
    Database db, {
    required int limit,
    int extraNew = 0,
  }) async {
    final learned = await db.query(
      'Cards',
      where: '$isLearned AND next_review_ts <= ?',
      whereArgs: [_nowTs],
      orderBy: 'next_review_ts, card_id',
      limit: limit,
    );
    final newLimit = (await quota(db)).today + extraNew;
    final room = limit - learned.length;
    if (newLimit <= 0 || room <= 0) return learned;
    final fresh = await db.query(
      'Cards',
      where: isNew,
      orderBy: 'created_at DESC, card_id',
      limit: newLimit < room ? newLimit : room,
    );
    return [...learned, ...fresh];
  }
}
