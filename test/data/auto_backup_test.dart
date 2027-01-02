import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:word_mate/data/data_sources/local/app_settings_dao.dart';
import 'package:word_mate/data/data_sources/local/auto_backup_store.dart';
import 'package:word_mate/data/data_sources/local/backup_dao.dart';
import 'package:word_mate/data/repositories/app_settings_repository_impl.dart';
import 'package:word_mate/data/repositories/backup_repository_impl.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDatabase db;
  late BackupRepositoryImpl repo;
  useTestDatabase((d) {
    db = d;
    repo = BackupRepositoryImpl(BackupDao(db.app));
  });

  const tables = ['AppSettings', 'Topics', 'Cards', 'ReviewHistory', 'Sentences'];
  Future<Map<String, Object?>> dump() async {
    final raw = await db.app.database;
    return {for (final t in tables) t: await raw.query(t)};
  }

  Future<File> dbFile() async => File(join(await getDatabasesPath(), 'word_mate.db'));

  Future<void> addData() async {
    final settings = AppSettingsRepositoryImpl(AppSettingsDao(db.app));
    await settings.saveNickname('An');
    await settings.saveDailyGoal(7);
    final topic = await db.cards.addTopic(name: 'Phỏng vấn', colorHex: '#123456');
    final id = await db.cards.addCard(word: '🍎 apple', meaning: 'táo', type: 'noun', topicId: topic);
    await db.cards.addCard(word: 'dog', meaning: 'chó');
    await db.cards.reviewCard(cardId: id, rating: 5);
    await db.sentences.add(cardId: id, text: 'An "apple" a day.');
  }

  test('không lưu khi chưa đăng ký hoặc chưa có từ; chỉ lưu lại khi có thay đổi', () async {
    await repo.autoBackup();
    expect(await repo.autoBackups(), isEmpty);
    await addData();
    await repo.autoBackup();
    final first = (await repo.autoBackups()).single;
    expect(first.words, 2);

    await repo.autoBackup();
    expect((await repo.autoBackups()).single.path, first.path);

    await db.cards.addCard(word: 'cat', meaning: 'mèo');
    await repo.autoBackup();
    expect((await repo.autoBackups()).single.words, 3);

    await (await db.app.database).delete('Cards');
    await repo.autoBackup();
    expect((await repo.autoBackups()).single.words, 3);
  });

  test('mở lại app: dữ liệu chưa đổi thì không lưu lại, có đổi hoặc giờ máy sai thì vẫn lưu', () async {
    BackupRepositoryImpl relaunch() => BackupRepositoryImpl(BackupDao(db.app));
    await addData();
    await repo.autoBackup();
    final first = (await repo.autoBackups()).single;
    final file = await dbFile();

    file.setLastModifiedSync(first.time.subtract(const Duration(minutes: 5)));
    await relaunch().autoBackup();
    expect((await repo.autoBackups()).single.path, first.path);

    // Ghi trong cùng giây với lần sao lưu: không chắc đã có trong đó nên lưu lại
    await db.cards.addCard(word: 'cat', meaning: 'mèo');
    file.setLastModifiedSync(first.time);
    await relaunch().autoBackup();
    final second = (await repo.autoBackups()).single;
    expect(second.words, 3);

    // Bản cũ mang giờ tương lai vì đồng hồ từng bị chỉnh
    final future = DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch;
    File(second.path).renameSync(join(dirname(second.path), 'auto_${future}_3.json.gz'));
    await db.cards.addCard(word: 'cow', meaning: 'bò');
    file.setLastModifiedSync(DateTime.now().subtract(const Duration(days: 1)));
    await relaunch().autoBackup();
    expect([for (final b in await repo.autoBackups()) b.words], contains(4));
  });

  test('dữ liệu trống: khôi phục y nguyên mọi bảng', () async {
    await addData();
    final before = await dump();
    await repo.autoBackup();
    final raw = await db.app.database;
    for (final t in tables.reversed) {
      await raw.delete(t);
    }
    await repo.restoreAll((await repo.latestAutoBackup())!, isDamaged: false);
    expect(await dump(), before);
  });

  for (final atStart in [true, false]) {
    test('file hỏng ${atStart ? 'phần đầu' : 'ở giữa'}: khôi phục đủ, giữ lại file hỏng', () async {
      await addData();
      for (var i = 0; i < 200; i++) {
        await db.cards.addCard(word: 'word $i', meaning: 'nghĩa $i');
      }
      final before = await dump();
      await repo.autoBackup();
      await (await db.app.database).close();
      final file = await dbFile();
      final bytes = file.readAsBytesSync();
      bytes.fillRange(atStart ? 0 : 4096, atStart ? 4096 : bytes.length, 0x5A);
      file.writeAsBytesSync(bytes);

      if (atStart) {
        await expectLater(db.reopen(), throwsA(anything));
      } else {
        try {
          await db.reopen();
        } catch (_) {}
      }
      repo = BackupRepositoryImpl(BackupDao(db.app));
      var healthy = false;
      try {
        healthy = await repo.isDataHealthy();
      } catch (_) {}
      expect(healthy, isFalse);

      await repo.restoreAll((await repo.latestAutoBackup())!, isDamaged: true);
      expect(await dump(), before);
      expect(await repo.isDataHealthy(), isTrue);
      expect(File('${file.path}.damaged').readAsBytesSync(), bytes);
      await db.cards.addCard(word: 'after', meaning: 'm');
    });
  }

  test('khôi phục lỗi giữa chừng: dữ liệu cũ còn nguyên', () async {
    await addData();
    final before = await dump();
    final bad = {
      'AppSettings': <Map<String, Object?>>[],
      'Cards': [<String, Object?>{'card_id': 1, 'word': null}],
    };
    await AutoBackupStore().write(bad);
    final backup = (await repo.latestAutoBackup())!;
    for (final isDamaged in [true, false]) {
      await expectLater(repo.restoreAll(backup, isDamaged: isDamaged), throwsA(anything));
      expect(await dump(), before);
    }
  });

  test('bản mới nhất không đọc được thì dùng bản trước đó', () async {
    final store = AutoBackupStore();
    await store.write({'Cards': [{}]}, now: DateTime(2026, 12, 1));
    await store.write({'Cards': [{}, {}]}, now: DateTime(2026, 12, 2));
    final newest = File((await store.list()).first.path);
    newest.writeAsBytesSync(newest.readAsBytesSync().sublist(0, 20));
    expect((await repo.latestAutoBackup())!.words, 1);
  });

  test('mỗi ngày giữ bản mới nhất và bản nhiều từ nhất, tổng cộng có giới hạn', () async {
    final store = AutoBackupStore();
    Future<void> write(DateTime time, int words) =>
        store.write({'Cards': List.generate(words, (_) => {})}, now: time);
    for (final (hour, words) in [(8, 5), (9, 9), (10, 3), (11, 4)]) {
      await write(DateTime(2026, 12, 1, hour), words);
    }
    expect([for (final b in await store.list()) (b.time.hour, b.words)], [(11, 4), (9, 9)]);
    for (var day = 2; day <= 20; day++) {
      await write(DateTime(2026, 12, day), 1);
    }
    final kept = await store.list();
    expect(kept, hasLength(AutoBackupStore.maxFiles));
    expect((kept.first.time.day, kept.last.time.day), (20, 11));
  });
}
