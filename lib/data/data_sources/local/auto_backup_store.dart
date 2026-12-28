import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:word_mate/domain/entities/auto_backup.dart';

typedef TableRows = Map<String, List<Map<String, Object?>>>;

/// Các file tự sao lưu (JSON nén), nằm cạnh file dữ liệu của app.
/// Tên file ghi sẵn giờ lưu và số từ để liệt kê mà không phải đọc file.
class AutoBackupStore {
  static const maxFiles = 10;
  static final _name = RegExp(r'^auto_(\d+)_(\d+)\.json\.gz$');

  Future<Directory> _directory() async => Directory(join(await getDatabasesPath(), 'backups'));

  /// Mới nhất trước.
  Future<List<AutoBackup>> list() async {
    final dir = await _directory();
    if (!await dir.exists()) return [];
    final backups = <AutoBackup>[];
    await for (final file in dir.list()) {
      final match = _name.firstMatch(basename(file.path));
      if (match == null) continue;
      backups.add(AutoBackup(
        path: file.path,
        time: DateTime.fromMillisecondsSinceEpoch(int.parse(match[1]!)),
        words: int.parse(match[2]!),
      ));
    }
    return backups..sort((a, b) => b.time.compareTo(a.time));
  }

  Future<void> write(TableRows tables, {DateTime? now}) async {
    final time = now ?? DateTime.now();
    final words = tables['Cards']!.length;
    final dir = await _directory();
    await dir.create(recursive: true);
    final path = join(dir.path, 'auto_${time.millisecondsSinceEpoch}_$words.json.gz');
    // Ghi ra file tạm trước, để app bị tắt giữa chừng không để lại bản dở dang.
    final temp = join(dir.path, 'writing.tmp');
    await _encode(tables, temp);
    await File(temp).rename(path);
    await _prune(AutoBackup(path: path, time: time, words: words));
  }

  /// Mỗi ngày giữ bản mới nhất và bản nhiều từ nhất (phòng khi lỡ xoá từ).
  Future<void> _prune(AutoBackup latest) async {
    final all = await list();
    final sameDay = [
      for (final b in all)
        if (b.path != latest.path && _isSameDay(b.time, latest.time)) b,
    ];
    AutoBackup? largest;
    for (final b in sameDay) {
      if (b.words > (largest?.words ?? latest.words)) largest = b;
    }
    final extra = {for (final b in sameDay) if (b.path != largest?.path) b.path};
    final kept = all.where((b) => !extra.contains(b.path));
    extra.addAll(kept.skip(maxFiles).map((b) => b.path));
    for (final path in extra) {
      await File(path).delete();
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Báo lỗi nếu file hỏng.
  Future<TableRows> read(AutoBackup backup) => _decode(backup.path);

  // Hai hàm tĩnh để isolate chỉ nhận đúng dữ liệu cần dùng.
  static Future<void> _encode(TableRows tables, String path) => Isolate.run(() => File(path)
      .writeAsBytesSync(gzip.encode(utf8.encode(jsonEncode({'format': 1, 'tables': tables}))), flush: true));

  static Future<TableRows> _decode(String path) => Isolate.run(() {
        final json = jsonDecode(utf8.decode(gzip.decode(File(path).readAsBytesSync())));
        if (json case {'tables': final Map<String, dynamic> tables} when tables['Cards'] is List) {
          return {
            for (final MapEntry(:key, :value) in tables.entries)
              key: (value as List).cast<Map<String, Object?>>().toList(),
          };
        }
        throw const FormatException('Not a backup file');
      });
}
