import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:word_mate/core/utils/csv_file_service.dart';
import 'package:word_mate/core/utils/home_widget_channel.dart';
import 'package:word_mate/core/utils/notification_service.dart';
import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/card_dao.dart';
import 'package:word_mate/data/data_sources/local/home_dao.dart';
import 'package:word_mate/data/data_sources/local/local_dictionary.dart';
import 'package:word_mate/data/repositories/card_repository_impl.dart';
import 'package:word_mate/data/data_sources/local/sentence_dao.dart';
import 'package:word_mate/data/repositories/sentence_repository_impl.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/services/word_details.dart';

/// DB SQLite thật, nằm trong thư mục tạm riêng cho từng test.
class TestDatabase {
  final Directory _dir;
  AppDatabase app = AppDatabase();
  late CardDao cardDao = CardDao(app);
  late HomeDao homeDao = HomeDao(app);
  late CardRepositoryImpl cards = CardRepositoryImpl(cardDao);
  late SentenceRepositoryImpl sentences = SentenceRepositoryImpl(SentenceDao(app));

  TestDatabase._(this._dir);

  static Future<TestDatabase> open() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dir = Directory.systemTemp.createTempSync('word_mate_test');
    await databaseFactory.setDatabasesPath(dir.path);
    final db = TestDatabase._(dir);
    await db.app.database;
    return db;
  }

  /// Đóng rồi mở lại, như khi người dùng cập nhật app.
  Future<void> reopen() async {
    await (await app.database).close();
    app = AppDatabase();
    cardDao = CardDao(app);
    homeDao = HomeDao(app);
    cards = CardRepositoryImpl(cardDao);
    sentences = SentenceRepositoryImpl(SentenceDao(app));
    await app.database;
  }

  Future<void> close() async {
    await (await app.database).close();
    _dir.deleteSync(recursive: true);
  }

  Future<Map<String, dynamic>> card(int id) async => (await cardDao.getCardById(id))!;

  Future<int> reviewCount() async =>
      (await (await app.database).query('ReviewHistory')).length;

  /// Giả lập thời gian trôi qua: đưa thẻ về trạng thái đến hạn.
  Future<void> makeDue(int id) async => (await app.database)
      .update('Cards', {'next_review_ts': 0}, where: 'card_id = ?', whereArgs: [id]);
}

class FakeDictionary implements DictionaryRepository {
  /// Giả lập không đọc được dữ liệu từ điển.
  bool isBroken = false;
  bool notFound = false;
  final List<String> lookups = [];

  @override
  Future<WordDetails?> lookUp(String word) async {
    lookups.add(word);
    if (isBroken) throw Exception('broken');
    if (notFound) return null;
    return WordDetails(ipa: '/$word/', senses: [
      for (final type in ['noun', 'adj', 'adv'])
        WordSense(type: type, definition: '$word $type definition', example: '$word $type example'),
    ]);
  }

  static final _real = LocalDictionary();

  @override
  Future<List<ExampleSentence>> examples(String word, {String meaning = '', int limit = 3}) async =>
      isBroken ? throw Exception('broken') : _real.examples(word, meaning: meaning, limit: limit);

  @override
  Future<List<MeaningSuggestion>> suggestMeanings(String word) => LocalDictionary().suggestMeanings(word);
}

class FakeNotifications implements NotificationService {
  bool isAllowed = true;
  final Map<int, String> scheduled = {};

  @override
  Future<bool> requestPermission() async => isAllowed;

  @override
  Future<bool> hasPermission() async => isAllowed;

  @override
  Future<void> schedule({
    required int id,
    required DateTime time,
    required String title,
    required String body,
    required String channelName,
  }) async => scheduled[id] = body;

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

/// Widget ngoài màn hình chính, ghi lại những gì app gửi ra.
class FakeHomeWidgets implements HomeWidgetChannel {
  FakeHomeWidgets({this.path});

  final String? path;
  final sent = <Map<String, dynamic>>[];
  final pinned = <PhoneWidget>[];
  bool pinnable = false;
  String? action;
  void Function()? tap;

  @override
  bool get isSupported => true;

  @override
  Future<String?> directory() async => path;

  @override
  Future<void> update(String json) async => sent.add(jsonDecode(json) as Map<String, dynamic>);

  @override
  Future<String?> takeAction() async {
    final taken = action;
    action = null;
    return taken;
  }

  @override
  void onAction(void Function() callback) => tap = callback;

  @override
  Future<bool> canPin() async => pinnable;

  @override
  Future<void> pin(PhoneWidget widget) async => pinned.add(widget);
}

class FakeFiles implements CsvFileService {
  Uint8List? content;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    content = bytes;
    return true;
  }

  @override
  Future<Uint8List?> pick() async => content;
}

/// Chờ bloc xử lý xong các event và ghi DB.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 80));

void useTestDatabase(void Function(TestDatabase db) onReady) {
  late TestDatabase db;
  setUp(() async => onReady(db = await TestDatabase.open()));
  tearDown(() => db.close());
}
