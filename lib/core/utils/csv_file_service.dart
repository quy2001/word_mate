import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Mở hộp thoại chọn file của hệ thống. Không cần quyền truy cập bộ nhớ.
class CsvFileService {
  static const _maxBytes = 10 * 1024 * 1024;

  /// Trả về false nếu người dùng huỷ.
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.platform.saveFile(fileName: fileName, bytes: bytes) != null;

  /// Trả về null nếu người dùng huỷ.
  ///
  /// Không lọc theo đuôi .csv vì Google Drive và Excel hay gán sai loại file,
  /// khiến file hợp lệ bị mờ đi; nội dung được kiểm tra khi đọc.
  Future<Uint8List?> pick() async {
    final result = await FilePicker.platform.pickFiles();
    final path = result?.files.single.path;
    if (path == null) return null;
    final file = File(path);
    if (await file.length() > _maxBytes) throw const FormatException('File too large');
    return file.readAsBytes();
  }
}
