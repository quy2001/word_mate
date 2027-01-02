import 'dart:io';
import 'dart:math';

import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDatabase db;
  useTestDatabase((d) => db = d);

  int daysAgoTs(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days, 12).millisecondsSinceEpoch ~/ 1000;
  }

  Future<int> addCardAt(int daysAgo) async => (await db.app.database)
      .insert('Cards', {'word': 'w$daysAgo', 'meaning': 'm', 'created_at': daysAgoTs(daysAgo)});

  group('chuỗi ngày', () {
    test('hôm nay chưa học thì chuỗi chưa mất', () async {
      for (var d = 1; d <= 5; d++) {
        await addCardAt(d);
      }
      expect(await db.homeDao.getDayStreak(), 5);
    });

    test('ôn tập cũng được tính là ngày học', () async {
      final id = await addCardAt(1);
      await db.cardDao.reviewCard(cardId: id, rating: 5);
      expect(await db.homeDao.getDayStreak(), 2);
    });

    test('chuỗi dài hơn một tháng khớp cách đếm từng ngày, kể cả ôn sát nửa đêm', () async {
      final database = await db.app.database;
      final random = Random(7);
      for (var round = 0; round < 12; round++) {
        await database.delete('ReviewHistory');
        await database.delete('Cards');
        final card = await addCardAt(200);
        final active = <int>{};
        for (var d = round.isEven ? 0 : 1; d < 100; d++) {
          if (random.nextInt(40) == 0) continue;
          active.add(d);
          if (d % 3 == 0) {
            await addCardAt(d);
          } else {
            final ts = daysAgoTs(d) + (random.nextBool() ? 43199 : -43200);
            await database.insert('ReviewHistory', {'card_id': card, 'review_ts': ts, 'rating': 3});
          }
        }
        var day = active.contains(0) ? 0 : 1, expected = 0;
        while (active.contains(day++)) {
          expected++;
        }
        expect(await db.homeDao.getDayStreak(), expected);
      }
    });

    test('từ học lần đầu hôm nay chỉ đếm một lần, không đếm từ đã học hôm trước', () async {
      final database = await db.app.database;
      final ids = [for (var i = 0; i < 3; i++) await addCardAt(5)];
      for (final (card, days) in [(ids[0], 0), (ids[0], 0), (ids[1], 3), (ids[1], 0), (ids[2], 2)]) {
        await database.insert('ReviewHistory', {'card_id': card, 'review_ts': daysAgoTs(days), 'rating': 3});
      }
      expect((await db.homeDao.getNewWordQuota()).startedToday, 1);
    });

    test('nghỉ trọn một ngày thì chuỗi về 0', () async {
      await addCardAt(2);
      expect(await db.homeDao.getDayStreak(), 0);
    });
  });

  test('số từ cần ôn không bị giới hạn ở 10', () async {
    for (var i = 0; i < 34; i++) {
      await db.cards.addCard(word: 'w$i', meaning: 'm');
    }
    await (await db.app.database).update('Cards', {'interval_days': 1, 'next_review_ts': 0});
    expect(await db.homeDao.getDueForReviewCount(), 34);
    expect((await db.homeDao.getStatistics())['dueWords'], 34);
  });

  test('học lại nhiều lần trong ngày không thành "đã biết"', () async {
    final id = await db.cards.addCard(word: 'a', meaning: 'm');
    for (var i = 0; i < 5; i++) {
      await db.cardDao.reviewCard(cardId: id, rating: 5);
    }
    final card = await db.card(id);
    expect((card['streak'], card['interval_days']), (1, 1));
    expect((await db.homeDao.getStatistics())['masteredWords'], 0);
    expect(await db.reviewCount(), 5);
  });

  test('quên một thẻ chưa đến hạn thì lịch được đặt lại, chỉ phạt một lần', () async {
    final id = await db.cards.addCard(word: 'a', meaning: 'm');
    await db.cardDao.reviewCard(cardId: id, rating: 5);
    await db.makeDue(id);
    await db.cardDao.reviewCard(cardId: id, rating: 5);
    await db.cardDao.reviewCard(cardId: id, rating: 1);
    await db.cardDao.reviewCard(cardId: id, rating: 1);
    final card = await db.card(id);
    expect((card['streak'], card['interval_days']), (0, 1));
    expect(card['easiness_factor'], closeTo(2.3, 1e-9));
  });

  test('tìm chủ đề bằng tên Việt lẫn Anh, không phân biệt hoa thường', () async {
    Future<List<Object?>> search(String q) async =>
        (await db.cardDao.getTopicsWithWordCount(searchQuery: q)).map((t) => t['name']).toList();
    expect(await search('Travel'), ['Du lịch']);
    expect(await search('đời'), ['Đời sống']);
    expect(await search('other'), ['Khác']);
    expect(await search('zzz'), isEmpty);
    expect(await search(''), hasLength(6));
  });

  test('phát hiện từ trùng theo từ và loại từ', () async {
    final id = await db.cards.addCard(word: 'Fast', meaning: 'm', type: 'adj');
    expect(await db.cards.cardExists(word: 'fast', type: 'Adj'), isTrue);
    expect(await db.cards.cardExists(word: 'fast', type: 'adv'), isFalse);
    expect(await db.cards.cardExists(word: 'fast', type: 'adj', excludeCardId: id), isFalse);
  });

  test('ôn hôm nay thì đầu ngày mai đã đến hạn', () async {
    final id = await db.cards.addCard(word: 'a', meaning: 'm');
    await db.cardDao.reviewCard(cardId: id, rating: 5);
    final now = DateTime.now();
    expect((await db.card(id))['next_review_ts'],
        DateTime(now.year, now.month, now.day + 1).millisecondsSinceEpoch ~/ 1000);
    expect(await db.cards.countDueCards(), 0);
  });

  test('tìm từ: có dấu, không dấu, chữ hoa, ký tự đặc biệt', () async {
    await db.cards.addCard(word: 'beautiful', meaning: 'Đẹp');
    await db.cards.addCard(word: 'cat', meaning: 'con mèo');
    await db.cards.addCard(word: 'percent', meaning: '100%');
    Future<List<Object?>> search(String q) async =>
        (await db.cardDao.getCards(searchQuery: q)).map((c) => c['word']).toList();
    expect(await search('đẹp'), ['beautiful']);
    expect(await search('dep'), ['beautiful']);
    expect(await search('ĐẸP'), ['beautiful']);
    expect(await search('meo'), ['cat']);
    expect(await search('mẹo'), isEmpty);
    expect(await search('CAT'), ['cat']);
    expect(await search('%'), ['percent']);
    expect((await db.cardDao.getTopicsWithWordCount(searchQuery: 'du lich')).single['name'], 'Du lịch');
  });

  group('giới hạn từ mới mỗi ngày', () {
    late List<int> ids;
    setUp(() async {
      ids = [for (var i = 0; i < 30; i++) await db.cards.addCard(word: 'w$i', meaning: 'm')];
      // Thêm 30 từ có thể vắt qua hai giây, làm đổi thứ tự từ mới
      await (await db.app.database).update('Cards', {'created_at': daysAgoTs(0)});
    });
    Future<List<Object?>> due({int extra = 0}) async =>
        (await db.cards.getDueForReviewCards(extraNew: extra)).map((c) => c['word']).toList();

    test('theo mục tiêu ngày; học xong thì hết, dù nhớ hay quên', () async {
      expect(await db.cards.countDueCards(), 10);
      expect(await due(), [for (var i = 0; i < 10; i++) 'w$i']);
      for (var i = 0; i < 10; i++) {
        await db.cards.reviewCard(cardId: ids[i], rating: i.isEven ? 5 : 1);
      }
      expect(await db.cards.countDueCards(), 0);
      expect(await due(), isEmpty);
      expect((await db.homeDao.getNewWordQuota()).later, 20);
      expect(await due(extra: 5), ['w10', 'w11', 'w12', 'w13', 'w14']);
    });

    test('đổi mục tiêu thì đổi theo, từ thêm gần nhất được học trước', () async {
      await (await db.app.database).insert('AppSettings', {'key': 'daily_goal', 'value': '3'});
      final raw = await db.app.database;
      await raw.update('Cards', {'created_at': 100});
      await db.cards.addCard(word: 'moi', meaning: 'm');
      expect(await due(), ['moi', 'w0', 'w1']);
    });

    test('từ đã học thì không bị giới hạn và đứng trước từ mới', () async {
      final raw = await db.app.database;
      for (final id in ids.take(15)) {
        await raw.update('Cards', {'interval_days': 6, 'next_review_ts': 1}, where: 'card_id = ?', whereArgs: [id]);
        await raw.insert('ReviewHistory', {'card_id': id, 'review_ts': 1, 'rating': 5});
      }
      expect(await db.cards.countDueCards(), 25);
      expect((await due()).take(15), [for (var i = 0; i < 15; i++) 'w$i']);
      expect((await db.homeDao.getDueForReviewWords()), hasLength(10));
    });

    test('hoàn tác thì trả lại lượt từ mới', () async {
      final snapshot = await db.cards.reviewCard(cardId: ids[0], rating: 5);
      expect(await db.cards.countDueCards(), 9);
      await db.cards.undoReview(snapshot!);
      expect(await db.cards.countDueCards(), 10);
    });
  });

  test('số từ đã học chỉ tăng khi học, không tăng khi thêm từ', () async {
    final ids = [for (var i = 0; i < 12; i++) await db.cards.addCard(word: 'w$i', meaning: 'm')];
    Future<(int, int)> learned() async =>
        ((await db.homeDao.getNewWordQuota()).startedToday, await db.homeDao.getLearnedWordsCount());
    expect(await learned(), (0, 0));
    await db.cards.reviewCard(cardId: ids[0], rating: 5);
    await db.cards.reviewCard(cardId: ids[0], rating: 5);
    await db.cards.reviewCard(cardId: ids[1], rating: 1);
    expect(await learned(), (2, 2));
    await (await db.app.database).update('ReviewHistory', {'review_ts': daysAgoTs(1)});
    expect(await learned(), (0, 2));
  });

  test('hoạt động hôm nay: từ đã xong, số từ thêm, 7 ngày ôn', () async {
    final a = await db.cards.addCard(word: 'a', meaning: 'm');
    final b = await db.cards.addCard(word: 'b', meaning: 'm');
    await addCardAt(3);
    await db.cards.reviewCard(cardId: a, rating: 5);
    await db.cards.reviewCard(cardId: a, rating: 5);
    await db.cards.reviewCard(cardId: b, rating: 1);
    final raw = await db.app.database;
    await raw.insert('ReviewHistory', {'card_id': a, 'review_ts': daysAgoTs(2), 'rating': 5});
    await raw.insert('ReviewHistory', {'card_id': a, 'review_ts': daysAgoTs(7), 'rating': 5});

    var today = await db.homeDao.getTodayActivity();
    expect(today.doneWords.map((w) => w['word']).toSet(), {'a', 'b'});
    expect((today.doneCount, today.addedCount, today.reviewsToday, today.totalReviews), (2, 2, 3, 5));
    expect(today.week.map((d) => d.count), [0, 0, 0, 0, 1, 0, 3]);

    await db.makeDue(a); // lại đến hạn thì chưa phải là xong
    today = await db.homeDao.getTodayActivity();
    expect(today.doneWords.map((w) => w['word']), ['b']);
    expect(today.doneCount, 1);
  });

  test('nhận ra chủ đề trùng tên', () async {
    final travel = await db.cards.findTopicId(' du LỊCH ');
    expect(travel, isPositive);
    expect(await db.cards.findTopicId('Travel'), travel);
    expect(await db.cards.findTopicId('Khác'), -1);
    expect(await db.cards.findTopicId('Phỏng vấn'), isNull);
  });

  test('nâng cấp từ DB cũ: giữ dữ liệu, đưa hạn ôn về đầu ngày', () async {
    final id = await db.cards.addCard(word: 'a', meaning: 'm');
    final fresh = await db.cards.addCard(word: 'b', meaning: 'm');
    final freshTs = (await db.card(fresh))['next_review_ts'];
    final raw = await db.app.database;
    await raw.update('Cards', {
      'interval_days': 1,
      'streak': 1,
      'next_review_ts': DateTime(2026, 5, 11, 21, 30).millisecondsSinceEpoch ~/ 1000,
    }, where: 'card_id = ?', whereArgs: [id]);
    for (final name in ['idx_cards_topic', 'idx_cards_due', 'idx_reviews_card', 'idx_reviews_ts']) {
      await raw.execute('DROP INDEX $name');
    }
    await raw.execute('PRAGMA user_version = 1');

    await db.reopen();
    final card = await db.card(id);
    expect(card['next_review_ts'], DateTime(2026, 5, 11).millisecondsSinceEpoch ~/ 1000);
    expect((card['word'], card['streak']), ('a', 1));
    expect((await db.card(fresh))['next_review_ts'], freshTs);
    expect((await (await db.app.database).rawQuery('PRAGMA user_version')).single.values.single, 4);
    expect(await db.cards.getTopics(), hasLength(6));
  });

  test('nâng cấp: sửa ngày tháng sai đã lỡ nhập từ file', () async {
    final raw = await db.app.database;
    final ms = await db.cards.addCard(word: 'a', meaning: 'm');
    final huge = await db.cards.addCard(word: 'b', meaning: 'm');
    final fine = await db.cards.addCard(word: 'c', meaning: 'm');
    final before = await db.card(fine);
    await raw.update('Cards', {'created_at': 1735200000000}, where: 'card_id = ?', whereArgs: [ms]);
    await raw.update('Cards', {'created_at': 17352000000000000, 'next_review_ts': 17352000000000000, 'interval_days': 999999999999},
        where: 'card_id = ?', whereArgs: [huge]);
    expect(await db.homeDao.getDayStreak(), 1); // chưa sửa cũng không được lỗi
    await raw.execute('PRAGMA user_version = 3');

    await db.reopen();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    expect((await db.card(ms))['created_at'], 1735200000);
    final repaired = await db.card(huge);
    expect(repaired['created_at'], closeTo(now, 60));
    expect(repaired['next_review_ts'], closeTo(now, 60));
    expect(repaired['interval_days'], 36500);
    expect(await db.card(fine), before);
  });

  test('file dữ liệu hỏng: báo lỗi và giữ nguyên file, sửa xong thì mở lại được', () async {
    final raw = await db.app.database;
    final file = File(raw.path);
    await db.cards.addCard(word: 'a', meaning: 'm');
    await raw.close();
    final good = file.readAsBytesSync();
    final broken = List.filled(good.length, 7);
    file.writeAsBytesSync(broken);

    final app = AppDatabase();
    await expectLater(app.database, throwsFormatException);
    expect(file.readAsBytesSync(), broken);

    file.writeAsBytesSync(good);
    expect(await (await app.database).query('Cards'), hasLength(1));
    await db.reopen();
  });
}
