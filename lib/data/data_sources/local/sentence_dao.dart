import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/card_dao.dart';

class SentenceDao {
  final AppDatabase _appDatabase;

  SentenceDao(this._appDatabase);

  Future<int> insert({required int cardId, required String text}) async {
    final db = await _appDatabase.database;
    return db.insert('Sentences', {
      'card_id': cardId,
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
  }

  Future<void> delete(int id) async {
    final db = await _appDatabase.database;
    await db.delete('Sentences', where: 'sentence_id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> ofCard(int cardId) async {
    final db = await _appDatabase.database;
    return db.query('Sentences',
        where: 'card_id = ?', whereArgs: [cardId], orderBy: 'created_at DESC, sentence_id DESC');
  }

  Future<List<Map<String, dynamic>>> wordsToUse({int? topicId, List<int>? cardIds, required int limit}) async {
    final db = await _appDatabase.database;
    final (where, args) = CardDao.scope(topicId: topicId, cardIds: cardIds);
    return db.rawQuery('''
      SELECT C.*,
        (SELECT COUNT(*) FROM Sentences S WHERE S.card_id = C.card_id) AS sentences,
        (SELECT MAX(review_ts) FROM ReviewHistory R WHERE R.card_id = C.card_id) AS last_review
      FROM Cards C WHERE $where
      ORDER BY interval_days > 0 DESC, sentences, last_review DESC, created_at DESC, card_id
      LIMIT ?
    ''', [...args, limit]);
  }
}
