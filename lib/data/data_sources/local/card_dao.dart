import 'package:sqflite/sqflite.dart';
import 'package:word_mate/common/utils.dart';
import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/due_words_query.dart';
import 'package:word_mate/domain/entities/review_snapshot.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';

class CardDao {
  final AppDatabase _appDatabase;

  CardDao(this._appDatabase);

  /// Insert a new card into the database
  Future<int> insertCard(Map<String, dynamic> cardData) async {
    final db = await _appDatabase.database;
    return db.insert('Cards', cardData);
  }

  Future<void> insertCards(List<Map<String, dynamic>> cards) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final card in cards) {
        batch.insert('Cards', card);
      }
      await batch.commit(noResult: true);
    });
  }

  /// Get all topics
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

  /// Insert a new topic
  Future<int> insertTopic(Map<String, dynamic> topicData) async {
    final db = await _appDatabase.database;
    return db.insert('Topics', topicData);
  }

  /// Get topics with word counts and search filter
  Future<List<Map<String, dynamic>>> getTopicsWithWordCount({String? searchQuery}) async {
    final db = await _appDatabase.database;
    final topics = await db.rawQuery('''
      SELECT T.*, COUNT(C.card_id) as word_count 
      FROM Topics T 
      LEFT JOIN Cards C ON T.topic_id = C.topic_id AND C.is_archived = 0
      GROUP BY T.topic_id 
      ORDER BY T.created_at DESC
    ''');
    final otherCount = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM Cards WHERE topic_id IS NULL AND is_archived = 0',
    ));

    final all = [
      ...topics,
      {
        'topic_id': -1,
        'name': 'Khác',
        'color_hex': '#5B657A',
        'is_default': 1,
        'created_at': 0,
        'word_count': otherCount ?? 0,
      },
    ];

    // Lọc bằng Dart vì LIKE của SQLite phân biệt hoa/thường với chữ có dấu,
    // và chủ đề mặc định cần tìm được bằng cả tên tiếng Anh.
    final query = searchQuery?.trim() ?? '';
    if (query.isEmpty) return all;
    return all.where((topic) {
      final name = topic['name'] as String;
      final alias = AppDatabase.englishTopicNames[name.toLowerCase()] ?? '';
      return VietnameseText.matches(name, query) || alias.contains(query.toLowerCase());
    }).toList();
  }

  /// Tìm chủ đề trùng tên (không phân biệt hoa/thường, gồm cả tên tiếng Anh của
  /// chủ đề mặc định). Trả về -1 nếu trùng với nhóm "Khác".
  Future<int?> findTopicId(String name) async {
    final target = name.trim().toLowerCase();
    if (target == 'khác' || target == 'other') return -1;
    final db = await _appDatabase.database;
    for (final topic in await db.query('Topics', orderBy: 'created_at DESC')) {
      final existing = (topic['name'] as String).trim().toLowerCase();
      if (existing == target || AppDatabase.englishTopicNames[existing] == target) {
        return topic['topic_id'] as int;
      }
    }
    return null;
  }

  /// Update name and color of a topic
  Future<int> updateTopic(int topicId, Map<String, dynamic> topicData) async {
    final db = await _appDatabase.database;
    return db.update('Topics', topicData, where: 'topic_id = ?', whereArgs: [topicId]);
  }

  /// Delete a topic by id
  Future<int> deleteTopic(int topicId) async {
    final db = await _appDatabase.database;
    return db.delete('Topics', where: 'topic_id = ?', whereArgs: [topicId]);
  }

  /// Get cards by topic_id (or all if null) and optional search query
  Future<List<Map<String, dynamic>>> getCards({int? topicId, String? searchQuery}) async {
    final db = await _appDatabase.database;
    String whereClause = 'is_archived = 0';
    List<dynamic> whereArgs = [];

    if (topicId != null) {
      if (topicId == -1) {
        whereClause += ' AND topic_id IS NULL';
      } else {
        whereClause += ' AND topic_id = ?';
        whereArgs.add(topicId);
      }
    }

    final cards = await db.query(
      'Cards',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC, card_id DESC',
    );

    // Lọc bằng Dart vì LIKE của SQLite phân biệt hoa/thường với chữ có dấu.
    final query = searchQuery?.trim() ?? '';
    if (query.isEmpty) return cards;
    return cards
        .where((c) =>
            VietnameseText.matches(c['word'] as String, query) ||
            VietnameseText.matches(c['meaning'] as String, query))
        .toList();
  }

  /// Get a single card by card_id
  Future<Map<String, dynamic>?> getCardById(int cardId) async {
    final db = await _appDatabase.database;
    final result = await db.query(
      'Cards',
      where: 'card_id = ? AND is_archived = 0',
      whereArgs: [cardId],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Delete a card by card_id (Soft delete or hard delete? The schema has `is_archived` which could be used for soft delete. Let's do a hard delete as it might be simpler, or soft delete by setting `is_archived = 1`. The request asks for delete, I'll do a hard delete for now.)
  Future<int> deleteCard(int cardId) async {
    final db = await _appDatabase.database;
    return db.delete('Cards', where: 'card_id = ?', whereArgs: [cardId]);
  }

  /// Update an existing card
  Future<int> updateCard(int cardId, Map<String, dynamic> cardData) async {
    final db = await _appDatabase.database;
    return db.update(
      'Cards',
      cardData,
      where: 'card_id = ?',
      whereArgs: [cardId],
    );
  }

  /// Các từ cần ôn hôm nay, xem [DueWordsQuery].
  Future<List<Map<String, dynamic>>> getDueForReviewCards({int limit = 50, int extraNew = 0}) async =>
      DueWordsQuery.list(await _appDatabase.database, limit: limit, extraNew: extraNew);

  /// Điều kiện chọn từ theo chủ đề (-1 là "Khác") hoặc theo danh sách id.
  static (String, List<Object?>) scope({int? topicId, List<int>? cardIds}) => (
        [
          'is_archived = 0',
          if (cardIds != null) 'card_id IN (${List.filled(cardIds.length, '?').join(',')})',
          if (topicId == -1) 'topic_id IS NULL' else if (topicId != null) 'topic_id = ?',
        ].join(' AND '),
        [...?cardIds, if (topicId != null && topicId != -1) topicId],
      );

  /// Từ cho bài tập: từ đến hạn trước, rồi tới từ còn yếu và ít luyện hôm nay.
  /// Không chọn chủ đề hay từ cụ thể thì chỉ lấy từ đã học, thiếu mới thêm từ mới
  /// trong giới hạn hôm nay.
  Future<List<Map<String, dynamic>>> getPracticeCards({
    int? topicId,
    List<int>? cardIds,
    required int limit,
  }) async {
    final db = await _appDatabase.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 1000;
    final (where, args) = scope(topicId: topicId, cardIds: cardIds);
    final isOpen = topicId == null && cardIds == null;
    final cards = await db.rawQuery('''
      SELECT C.* FROM Cards C
      WHERE $where ${isOpen ? 'AND interval_days > 0' : ''}
      ORDER BY interval_days > 0 DESC, next_review_ts <= ? DESC,
        interval_days + 3 * (SELECT COUNT(*) FROM ReviewHistory R WHERE R.card_id = C.card_id AND review_ts >= ?),
        RANDOM()
      LIMIT ?
    ''', [...args, now.millisecondsSinceEpoch ~/ 1000, today, limit]);
    if (!isOpen || cards.length >= limit) return cards;
    final quota = (await DueWordsQuery.quota(db)).today;
    final room = limit - cards.length;
    final fresh = quota <= 0
        ? const <Map<String, dynamic>>[]
        : await db.query('Cards',
            where: DueWordsQuery.isNew, orderBy: 'created_at DESC, card_id', limit: quota < room ? quota : room);
    return [...cards, ...fresh];
  }

  Future<int> countDueCards() async => DueWordsQuery.count(await _appDatabase.database);

  /// Bổ sung dữ liệu từ điển cho thẻ đang thiếu. Chỉ điền vào ô trống, và bỏ qua
  /// nếu từ đã bị sửa trong lúc tra.
  Future<void> fillWordDetails(
    int cardId, {
    required String word,
    required String ipa,
    required String example,
  }) async {
    final db = await _appDatabase.database;
    await db.rawUpdate('''
      UPDATE Cards SET
        ipa = CASE WHEN IFNULL(ipa, '') = '' THEN ? ELSE ipa END,
        example = CASE WHEN IFNULL(example, '') = '' THEN ? ELSE example END
      WHERE card_id = ? AND word = ?
    ''', [ipa, example, cardId, word]);
  }

  /// Tìm thẻ trùng cả từ lẫn loại từ (không phân biệt hoa/thường)
  Future<bool> cardExists({required String word, String? type, int? excludeCardId}) async {
    final db = await _appDatabase.database;
    final result = await db.query(
      'Cards',
      columns: ['card_id'],
      where: "LOWER(word) = LOWER(?) AND LOWER(IFNULL(type, '')) = LOWER(?) "
          'AND card_id != ? AND is_archived = 0',
      whereArgs: [word.trim(), type ?? '', excludeCardId ?? -1],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  /// Ghi nhận một lượt ôn và cập nhật lịch ôn.
  ///
  /// Thẻ chưa đến hạn mà trả lời đúng chỉ được tính là luyện tập thêm: vẫn lưu
  /// lịch sử nhưng không dời lịch, để học lại liên tục không làm thẻ thành
  /// "đã biết". Trả lời sai thì lịch luôn được đặt lại.
  ///
  /// Trả về trạng thái trước lượt ôn để có thể hoàn tác.
  Future<ReviewSnapshot?> reviewCard({
    required int cardId,
    required int rating, // 0 - 5
    int durationMs = 0,
  }) async {
    final db = await _appDatabase.database;
    final now = DateTime.now();
    final nowTs = now.millisecondsSinceEpoch ~/ 1000;

    return db.transaction((txn) async {
      final rows = await txn.query('Cards', where: 'card_id = ?', whereArgs: [cardId], limit: 1);
      if (rows.isEmpty) return null;
      final card = rows.first;

      final current = SrsState(
        streak: (card['streak'] as int?) ?? 0,
        intervalDays: (card['interval_days'] as int?) ?? 0,
        easinessFactor: ((card['easiness_factor'] as num?) ?? SrsScheduler.maxEasiness).toDouble(),
      );
      final nextReviewTs = (card['next_review_ts'] as int?) ?? 0;

      final isDue = nextReviewTs <= nowTs;
      final isLapse = rating < 3 && current.streak > 0;
      if (isDue || isLapse) {
        final next = SrsScheduler.next(current, rating);
        await txn.update(
          'Cards',
          {
            'streak': next.streak,
            'interval_days': next.intervalDays,
            'easiness_factor': next.easinessFactor,
            'next_review_ts': SrsScheduler.nextReviewTs(now, next.intervalDays),
          },
          where: 'card_id = ?',
          whereArgs: [cardId],
        );
      }

      final reviewId = await txn.insert('ReviewHistory', {
        'card_id': cardId,
        'review_ts': nowTs,
        'rating': rating,
        'duration_ms': durationMs,
      });

      return ReviewSnapshot(
        reviewId: reviewId,
        cardId: cardId,
        streak: current.streak,
        intervalDays: current.intervalDays,
        easinessFactor: current.easinessFactor,
        nextReviewTs: nextReviewTs,
      );
    });
  }

  /// Hoàn tác một lượt ôn: khôi phục lịch ôn và xoá khỏi lịch sử
  Future<void> undoReview(ReviewSnapshot snapshot) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.update(
        'Cards',
        {
          'streak': snapshot.streak,
          'interval_days': snapshot.intervalDays,
          'easiness_factor': snapshot.easinessFactor,
          'next_review_ts': snapshot.nextReviewTs,
        },
        where: 'card_id = ?',
        whereArgs: [snapshot.cardId],
      );
      await txn.delete('ReviewHistory', where: 'review_id = ?', whereArgs: [snapshot.reviewId]);
    });
  }
}
