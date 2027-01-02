import 'package:flutter/foundation.dart';
import 'package:word_mate/data/data_sources/local/auto_backup_store.dart';
import 'package:word_mate/data/data_sources/local/backup_dao.dart';
import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/domain/entities/backup_card.dart';
import 'package:word_mate/domain/repositories/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  final BackupDao _dao;
  final _store = AutoBackupStore();
  Future<void>? _running;
  int? _savedChanges;

  BackupRepositoryImpl(this._dao);

  @override
  Future<List<BackupCard>> exportCards() => _dao.exportCards();

  @override
  Future<ImportResult> importCards(List<BackupCard> cards, {int invalid = 0}) async {
    final added = await _dao.importCards(cards);
    return ImportResult(added: added, duplicates: cards.length - added, invalid: invalid);
  }

  @override
  Future<void> autoBackup() => _running ??= _autoBackup().whenComplete(() => _running = null);

  Future<void> _autoBackup() async {
    try {
      if (_savedChanges == null && await _isSavedBefore()) return;
      // Lấy giờ trước khi đọc: dữ liệu đổi sau đó thì vẫn mới hơn bản này
      final time = DateTime.now();
      final snapshot = await _dao.snapshot(unlessChanges: _savedChanges);
      if (snapshot == null) return;
      await _store.write(snapshot.tables, now: time);
      _savedChanges = snapshot.changes;
    } catch (e) {
      debugPrint('Auto backup error: $e');
    }
  }

  /// Lần mở app trước đã sao lưu và từ đó dữ liệu không đổi, nên khỏi đọc lại hết.
  Future<bool> _isSavedBefore() async {
    final latest = (await _store.list()).firstOrNull;
    // Giờ máy từng bị chỉnh tới tương lai thì không tin được
    if (latest == null || latest.time.isAfter(DateTime.now())) return false;
    // Giờ sửa file có thể bị làm tròn xuống tới giây
    return (await _dao.modifiedAt()).add(const Duration(seconds: 1)).isBefore(latest.time);
  }

  @override
  Future<List<AutoBackup>> autoBackups() => _store.list();

  @override
  Future<AutoBackup?> latestAutoBackup() async {
    for (final backup in await _store.list()) {
      try {
        await _store.read(backup);
        return backup;
      } catch (e) {
        debugPrint('Unreadable backup: $e');
      }
    }
    return null;
  }

  @override
  Future<List<BackupCard>> readAutoBackup(AutoBackup backup) async =>
      BackupDao.cardsOf(await _store.read(backup));

  @override
  Future<bool> isDataHealthy() => _dao.isHealthy();

  @override
  Future<void> restoreAll(AutoBackup backup, {required bool isDamaged}) async {
    await _dao.replaceAll(await _store.read(backup), isDamaged: isDamaged);
    _savedChanges = null;
  }
}
