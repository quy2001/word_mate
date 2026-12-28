import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';
import 'package:word_mate/domain/services/vocabulary_csv.dart';

class AppDatabase {
  static const String _databaseName = "word_mate.db";
  static const int _databaseVersion = 4;

  static const List<Map<String, dynamic>> defaultTopics = [
    {
      'name': 'Giao tiếp',
      'color_hex': '#9E5DF2', // Purple
      'is_default': 1,
      'created_at': 50,
    },
    {
      'name': 'Đời sống',
      'color_hex': '#2FE3D6', // Teal
      'is_default': 1,
      'created_at': 40,
    },
    {
      'name': 'Công việc',
      'color_hex': '#338BFF', // Blue
      'is_default': 1,
      'created_at': 30,
    },
    {
      'name': 'Du lịch',
      'color_hex': '#FFB82E', // Amber / Yellow
      'is_default': 1,
      'created_at': 20,
    },
    {
      'name': 'Học thuật',
      'color_hex': '#FF5E99', // Pink
      'is_default': 1,
      'created_at': 10,
    },
  ];

  /// Tên tiếng Anh (chữ thường) của chủ đề mặc định, để tìm kiếm ở cả 2 ngôn ngữ
  static const Map<String, String> englishTopicNames = {
    'giao tiếp': 'communication',
    'đời sống': 'daily life',
    'công việc': 'work & career',
    'du lịch': 'travel',
    'học thuật': 'academic & ielts',
    'khác': 'other',
  };

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, _databaseName);

    await _checkFile(path);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: _onConfigure,
      onOpen: _onOpen,
    );
  }

  /// Cất file hỏng sang tên khác rồi chạy [fill] trên file mới. [fill] lỗi thì
  /// đưa file cũ về chỗ cũ.
  Future<void> replaceDamagedFile(Future<void> Function() fill) async {
    final path = join(await getDatabasesPath(), _databaseName);
    await _close();
    await _moveFiles(path, '$path.damaged');
    try {
      await fill();
    } catch (_) {
      await _close();
      await _moveFiles('$path.damaged', path);
      rethrow;
    }
  }

  Future<void> _close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }

  /// Chuyển cả các file phụ của SQLite, vì file phụ cũ sẽ làm hỏng file mới.
  static Future<void> _moveFiles(String from, String to) async {
    for (final suffix in ['', '-journal', '-wal', '-shm']) {
      final target = File('$to$suffix');
      if (await target.exists()) await target.delete();
      final source = File('$from$suffix');
      if (await source.exists()) await source.rename(target.path);
    }
  }

  Future<void> _onConfigure(Database db) async {
    // Add support for foreign keys
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createIndexes(db);
      // Hạn ôn trước đây tính đúng 24 giờ mỗi ngày; đưa về đầu ngày như cách tính mới.
      await db.execute('''
        UPDATE Cards SET next_review_ts =
          CAST(strftime('%s', date(next_review_ts, 'unixepoch', 'localtime'), 'utc') AS INTEGER)
        WHERE interval_days > 0 AND next_review_ts IS NOT NULL
      ''');
    }
    if (oldVersion < 3) await _createSentences(db);
    if (oldVersion < 4) await _repairTimes(db);
  }

  /// Bản cũ nhận cả ngày tháng sai từ file nhập (tính bằng mili giây, hoặc quá
  /// lớn), làm trang chủ và danh sách từ không hiện được.
  Future<void> _repairTimes(Database db) async {
    const max = VocabularyCsv.maxTimestamp;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final column in ['created_at', 'next_review_ts']) {
      await db.execute('UPDATE Cards SET $column = $column / 1000 WHERE $column > $max');
      await db.execute('UPDATE Cards SET $column = $now WHERE $column > $max OR $column < 0');
    }
    await db.execute('UPDATE Cards SET interval_days = ${SrsScheduler.maxIntervalDays} '
        'WHERE interval_days > ${SrsScheduler.maxIntervalDays}');
  }

  /// Android tự xoá file hỏng rồi tạo file trống khi mở. Báo lỗi trước lúc đó để
  /// dữ liệu còn trong máy.
  static Future<void> _checkFile(String path) async {
    const signature = 'SQLite format 3';
    final file = File(path);
    if (!await file.exists() || await file.length() == 0) return;
    final reader = await file.open();
    try {
      final start = String.fromCharCodes(await reader.read(signature.length));
      if (start != signature) throw const FormatException('Damaged database file');
    } finally {
      await reader.close();
    }
  }

  /// Câu người dùng tự đặt với từng từ
  Future<void> _createSentences(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Sentences (
        sentence_id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER NOT NULL,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (card_id) REFERENCES Cards(card_id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_sentences_card ON Sentences(card_id)');
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('CREATE INDEX IF NOT EXISTS idx_cards_topic ON Cards(topic_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_cards_due ON Cards(next_review_ts)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_reviews_card ON ReviewHistory(card_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_reviews_ts ON ReviewHistory(review_ts)');
  }

  Future<void> _onOpen(Database db) async {
    await _seedDefaultTopics(db);
  }

  Future<void> _seedDefaultTopics(Database db) async {
    final seeded = await db.query(
      'AppSettings',
      where: 'key = ?',
      whereArgs: ['default_topics_seeded'],
    );
    if (seeded.isNotEmpty && seeded.first['value'] == 'true') {
      return;
    }

    final batch = db.batch();
    for (final topic in defaultTopics) {
      batch.insert('Topics', topic);
    }
    batch.insert('AppSettings', {
      'key': 'default_topics_seeded',
      'value': 'true',
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    await batch.commit(noResult: true);
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Bảng AppSettings
    await db.execute('''
      CREATE TABLE AppSettings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    // 2. Bảng Topics
    await db.execute('''
      CREATE TABLE Topics (
        topic_id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color_hex TEXT DEFAULT '#FFFFFF',
        is_default INTEGER DEFAULT 0,
        created_at INTEGER
      )
    ''');

    // 3. Bảng Cards
    await db.execute('''
      CREATE TABLE Cards (
        card_id INTEGER PRIMARY KEY AUTOINCREMENT,
        topic_id INTEGER,
        word TEXT NOT NULL,
        meaning TEXT NOT NULL,
        type TEXT,
        ipa TEXT,
        example TEXT,
        image_path TEXT,
        audio_path TEXT,
        is_archived INTEGER DEFAULT 0,
        created_at INTEGER NOT NULL,
        next_review_ts INTEGER DEFAULT (CAST(strftime('%s','now') AS INTEGER)),
        interval_days INTEGER DEFAULT 0,
        easiness_factor REAL DEFAULT 2.5,
        streak INTEGER DEFAULT 0,
        FOREIGN KEY (topic_id) REFERENCES Topics(topic_id) ON DELETE SET NULL
      )
    ''');

    // 4. Bảng ReviewHistory
    await db.execute('''
      CREATE TABLE ReviewHistory (
        review_id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER,
        review_ts INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        duration_ms INTEGER,
        FOREIGN KEY (card_id) REFERENCES Cards(card_id) ON DELETE CASCADE
      )
    ''');

    await _createSentences(db);
    await _createIndexes(db);

    // Seed initial default topics
    await _seedDefaultTopics(db);
  }
}
