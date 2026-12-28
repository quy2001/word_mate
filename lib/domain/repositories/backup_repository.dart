import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/domain/entities/backup_card.dart';

abstract class BackupRepository {
  Future<List<BackupCard>> exportCards();

  /// Thêm các từ chưa có; từ đã có được giữ nguyên.
  Future<ImportResult> importCards(List<BackupCard> cards, {int invalid = 0});

  /// Tự lưu một bản trong máy nếu dữ liệu đã thay đổi. Không báo lỗi ra ngoài.
  Future<void> autoBackup();

  /// Các bản đã tự lưu, mới nhất trước.
  Future<List<AutoBackup>> autoBackups();

  /// Bản mới nhất còn đọc được, null nếu không có.
  Future<AutoBackup?> latestAutoBackup();

  /// Các từ trong một bản tự lưu, để thêm lại bằng [importCards].
  Future<List<BackupCard>> readAutoBackup(AutoBackup backup);

  /// File dữ liệu có còn nguyên vẹn không.
  Future<bool> isDataHealthy();

  /// Thay toàn bộ dữ liệu bằng bản tự lưu. [isDamaged]: cất file hỏng sang bên
  /// rồi tạo file mới. Lỗi giữa chừng thì mọi thứ như cũ.
  Future<void> restoreAll(AutoBackup backup, {required bool isDamaged});
}
