import 'dart:io';

import 'package:sqflite/sqflite.dart';
import 'package:word_mate/common/constants.dart';
import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/auto_backup_store.dart';
import 'package:word_mate/domain/entities/backup_card.dart';

class BackupDao {
  final AppDatabase _appDatabase;

  BackupDao(this._appDatabase);

  /// Bảng cha đứng trước bảng con, để chèn lại không vướng khoá ngoại.
  static const _tables = ['AppSettings', 'Topics', 'Cards', 'ReviewHistory', 'Sentences'];

  Future<List<BackupCard>> exportCards() async {
    final db = await _appDatabase.database;
    return db.transaction((txn) async => cardsOf({
          'Topics': await txn.query('Topics'),
          'Cards': await txn.query('Cards', orderBy: 'created_at, card_id'),
          'ReviewHistory': await txn.query('ReviewHistory', orderBy: 'review_ts, review_id'),
          'Sentences': await txn.query('Sentences', orderBy: 'created_at, sentence_id'),
        }));
  }

  /// Ghép các bảng thành danh sách từ kèm chủ đề, lịch sử ôn và câu tự đặt.
  static List<BackupCard> cardsOf(TableRows tables) {
    final topics = {for (final t in tables['Topics'] ?? const []) t['topic_id']: t};
    final reviews = <int, List<({int ts, int rating})>>{};
    for (final r in tables['ReviewHistory'] ?? const []) {
      final cardId = r['card_id'] as int?;
      if (cardId == null) continue;
      reviews
          .putIfAbsent(cardId, () => [])
          .add((ts: r['review_ts'] as int, rating: r['rating'] as int));
    }
    final sentences = <int, List<({int ts, String text})>>{};
    for (final s in tables['Sentences'] ?? const []) {
      sentences
          .putIfAbsent(s['card_id'] as int, () => [])
          .add((ts: s['created_at'] as int, text: s['text'] as String));
    }
    return [
      for (final c in tables['Cards']!)
        if (c['is_archived'] != 1)
          BackupCard(
            word: c['word'] as String,
            meaning: c['meaning'] as String,
            type: c['type'] as String?,
            topic: topics[c['topic_id']]?['name'] as String?,
            topicColor: topics[c['topic_id']]?['color_hex'] as String?,
            ipa: c['ipa'] as String? ?? '',
            example: c['example'] as String? ?? '',
            audioPath: c['audio_path'] as String? ?? '',
            createdAt: c['created_at'] as int?,
            nextReviewTs: c['next_review_ts'] as int?,
            intervalDays: c['interval_days'] as int? ?? 0,
            easinessFactor: (c['easiness_factor'] as num? ?? 2.5).toDouble(),
            streak: c['streak'] as int? ?? 0,
            reviews: reviews[c['card_id']] ?? const [],
            sentences: sentences[c['card_id']] ?? const [],
          ),
    ];
  }

  /// Toàn bộ dữ liệu, kèm số lần ghi tới lúc đó. Trả về null nếu chưa có gì đáng
  /// lưu, hoặc số lần ghi vẫn là [unlessChanges].
  Future<({TableRows tables, int changes})?> snapshot({int? unlessChanges}) async {
    final db = await _appDatabase.database;
    return db.transaction((txn) async {
      final changes = Sqflite.firstIntValue(await txn.rawQuery('SELECT total_changes()'))!;
      if (changes == unlessChanges) return null;
      final tables = {for (final table in _tables) table: await txn.query(table)};
      final isRegistered = tables['AppSettings']!
          .any((s) => s['key'] == Constants.keyNickname && (s['value'] as String? ?? '').isNotEmpty);
      // Không để dữ liệu trống đẩy mất các bản sao lưu tốt.
      if (!isRegistered || tables['Cards']!.isEmpty) return null;
      return (tables: tables, changes: changes);
    });
  }

  /// Lần cuối file dữ liệu bị ghi, kể cả phần SQLite còn để ở file -wal.
  Future<DateTime> modifiedAt() async {
    final path = (await _appDatabase.database).path;
    final main = await File(path).lastModified();
    final wal = File('$path-wal');
    if (!await wal.exists()) return main;
    final pending = await wal.lastModified();
    return pending.isAfter(main) ? pending : main;
  }

  Future<bool> isHealthy() async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery('PRAGMA quick_check(1)');
    return result.isNotEmpty && result.first.values.first == 'ok';
  }

  Future<void> replaceAll(TableRows tables, {required bool isDamaged}) => isDamaged
      ? _appDatabase.replaceDamagedFile(() => _replaceRows(tables))
      : _replaceRows(tables);

  Future<void> _replaceRows(TableRows tables) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      for (final table in _tables.reversed) {
        await txn.delete(table);
      }
      for (final table in _tables) {
        // Bản sao lưu có thể do phiên bản khác của app tạo ra.
        final columns = {for (final c in await txn.rawQuery('PRAGMA table_info($table)')) c['name']};
        final batch = txn.batch();
        for (final row in tables[table] ?? const <Map<String, Object?>>[]) {
          batch.insert(table, {
            for (final MapEntry(:key, :value) in row.entries)
              if (columns.contains(key)) key: value,
          });
        }
        await batch.commit(noResult: true);
      }
    });
  }

  /// Trả về số từ đã thêm. Lỗi giữa chừng thì không thêm gì cả.
  Future<int> importCards(List<BackupCard> cards) async {
    final db = await _appDatabase.database;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    return db.transaction((txn) async {
      final existing = {
        for (final c in await txn.query('Cards', columns: ['word', 'type'], where: 'is_archived = 0'))
          _cardKey(c['word'] as String, c['type'] as String?),
      };
      final topicIds = <String, int?>{'khác': null, 'other': null};
      for (final t in await txn.query('Topics')) {
        final name = _normalize(t['name'] as String);
        topicIds[name] = t['topic_id'] as int;
        final english = AppDatabase.englishTopicNames[name];
        if (english != null) topicIds.putIfAbsent(english, () => t['topic_id'] as int);
      }

      var added = 0;
      for (final card in cards) {
        if (!existing.add(_cardKey(card.word, card.type))) continue;

        int? topicId;
        final topic = card.topic;
        if (topic != null) {
          final key = _normalize(topic);
          if (!topicIds.containsKey(key)) {
            topicIds[key] = await txn.insert('Topics', {
              'name': topic.trim(),
              'created_at': now,
              'color_hex': card.topicColor ?? '#9E5DF2',
            });
          }
          topicId = topicIds[key];
        }

        final cardId = await txn.insert('Cards', {
          'word': card.word,
          'meaning': card.meaning,
          'type': card.type,
          'topic_id': topicId,
          'ipa': card.ipa,
          'example': card.example,
          'audio_path': card.audioPath,
          'created_at': card.createdAt ?? now,
          'next_review_ts': card.nextReviewTs ?? now,
          'interval_days': card.intervalDays,
          'easiness_factor': card.easinessFactor,
          'streak': card.streak,
        });
        for (final r in card.reviews) {
          await txn.insert('ReviewHistory', {
            'card_id': cardId,
            'review_ts': r.ts,
            'rating': r.rating,
            'duration_ms': 0,
          });
        }
        for (final s in card.sentences) {
          await txn.insert('Sentences', {'card_id': cardId, 'text': s.text, 'created_at': s.ts});
        }
        added++;
      }
      return added;
    });
  }

  static String _normalize(String text) => text.trim().toLowerCase();

  static String _cardKey(String word, String? type) =>
      '${_normalize(word)}|${_normalize(type ?? '')}';
}
