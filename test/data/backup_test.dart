import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/backup_dao.dart';
import 'package:word_mate/data/repositories/backup_repository_impl.dart';
import 'package:word_mate/domain/entities/backup_card.dart';
import 'package:word_mate/domain/services/vocabulary_csv.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDatabase db;
  useTestDatabase((d) => db = d);

  test('sao lưu, xoá hết, khôi phục: giữ nguyên từ, chủ đề, lịch ôn và lịch sử', () async {
    final repo = BackupRepositoryImpl(BackupDao(db.app));
    final custom = await db.cards.addTopic(name: 'Phỏng vấn', colorHex: '#123456');
    final a = await db.cards.addCard(word: 'cat', meaning: 'mèo', type: 'noun', topicId: custom, ipa: '/kæt/');
    await db.cards.addCard(word: 'dog', meaning: 'chó', topicId: 1);
    await db.cards.addCard(word: 'run', meaning: 'chạy');
    await db.cards.reviewCard(cardId: a, rating: 5);
    await db.sentences.add(cardId: a, text: 'My cat, "Miu", is 3@home; ok?');
    await db.sentences.add(cardId: a, text: 'Two cats sleep.');
    final bytes = VocabularyCsv.encode(await repo.exportCards());

    Future<List<Map<String, Object?>>> snapshot() async => (await db.app.database).rawQuery('''
      SELECT word, meaning, type, IFNULL(ipa, '') ipa, C.created_at, next_review_ts, interval_days, easiness_factor,
        streak, T.name, T.color_hex, (SELECT GROUP_CONCAT(rating || '@' || review_ts) FROM ReviewHistory R
        WHERE R.card_id = C.card_id) reviews,
        (SELECT GROUP_CONCAT(text || created_at, '|') FROM Sentences S WHERE S.card_id = C.card_id) sentences
      FROM Cards C LEFT JOIN Topics T ON T.topic_id = C.topic_id ORDER BY word''');
    final before = await snapshot();
    final streak = await db.homeDao.getDayStreak();

    final raw = await db.app.database;
    await raw.delete('Cards');
    await raw.delete('Topics', where: 'topic_id = ?', whereArgs: [custom]);
    final file = VocabularyCsv.decode(bytes);
    final result = await repo.importCards(file.cards);

    expect((result.added, result.duplicates), (3, 0));
    expect(await snapshot(), before);
    expect(await db.homeDao.getDayStreak(), streak);
    // Nhập lại lần nữa không tạo từ trùng.
    expect((await repo.importCards(file.cards)).duplicates, 3);
    expect(await snapshot(), before);
  });

  test('từ đã có được giữ nguyên, chủ đề khớp không phân biệt hoa thường và tiếng Anh', () async {
    final repo = BackupRepositoryImpl(BackupDao(db.app));
    await db.cards.addCard(word: 'Cat', meaning: 'mèo của tôi');
    final topics = (await db.cards.getTopics()).length;
    final result = await repo.importCards(const [
      BackupCard(word: 'cat', meaning: 'khác'),
      BackupCard(word: 'trip', meaning: 'chuyến đi', topic: 'DU LỊCH'),
      BackupCard(word: 'tour', meaning: 'chuyến tham quan', topic: 'Travel'),
      BackupCard(word: 'etc', meaning: 'vân vân', topic: 'Khác'),
    ], invalid: 2);
    expect((result.added, result.duplicates, result.invalid), (3, 1, 2));
    expect((await db.cards.getTopics()).length, topics);
    final cards = {for (final c in await db.cardDao.getCards()) c['word']: c};
    expect(cards['Cat']!['meaning'], 'mèo của tôi');
    expect(cards['trip']!['topic_id'], isNotNull);
    expect(cards['trip']!['topic_id'], cards['tour']!['topic_id']);
    expect(cards['etc']!['topic_id'], isNull);
  });
}
