import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:word_mate/domain/entities/backup_card.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';

/// Chuyển danh sách từ sang CSV và ngược lại.
///
/// File xuất ra giữ đủ tiến độ học. File nhập có thể đơn giản hơn: chỉ cần cột
/// từ và cột nghĩa, có hoặc không có dòng tiêu đề, ngăn cách bằng `,` `;` hoặc tab.
class VocabularyCsv {
  static const _columns = [
    'word', 'meaning', 'type', 'topic', 'example', 'ipa', 'audio', 'topic_color', //
    'created_at', 'next_review_ts', 'interval_days', 'easiness_factor', 'streak', 'reviews', 'sentences',
  ];

  static const _headerAliases = {
    'từ': 'word',
    'từ vựng': 'word',
    'english': 'word',
    'nghĩa': 'meaning',
    'vietnamese': 'meaning',
    'loại từ': 'type',
    'chủ đề': 'topic',
    'ví dụ': 'example',
    'phiên âm': 'ipa',
  };

  static const _typeAliases = {
    'noun': 'noun',
    'n': 'noun',
    'danh từ': 'noun',
    'verb': 'verb',
    'v': 'verb',
    'động từ': 'verb',
    'adj': 'adj',
    'adjective': 'adj',
    'tính từ': 'adj',
    'adv': 'adv',
    'adverb': 'adv',
    'trạng từ': 'adv',
    'other': 'other',
    'khác': 'other',
  };

  static Uint8List encode(List<BackupCard> cards) {
    final out = StringBuffer();
    void writeRow(List<Object?> cells) =>
        out.write('${cells.map((c) => _quote('${c ?? ''}')).join(',')}\r\n');

    writeRow(_columns);
    for (final c in cards) {
      writeRow([
        c.word, c.meaning, c.type, c.topic, c.example, c.ipa, c.audioPath, c.topicColor, //
        c.createdAt, c.nextReviewTs, c.intervalDays, c.easinessFactor, c.streak,
        c.reviews.map((r) => '${r.rating}@${r.ts}').join(' '),
        c.sentences.map((s) => '${s.ts}@${s.text}').join('\n'),
      ]);
    }
    // BOM giúp Excel nhận ra UTF-8 và hiện đúng tiếng Việt.
    return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(out.toString())]);
  }

  /// Ném [FormatException] nếu file không phải văn bản UTF-8 hoặc không có cột
  /// từ và nghĩa.
  static ({List<BackupCard> cards, int invalid}) decode(List<int> bytes) {
    var text = utf8.decode(bytes);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    if (text.contains('\u0000')) throw const FormatException('Not a text file');

    final rows = _parse(text, _detectDelimiter(text))
        .where((row) => row.any((cell) => cell.trim().isNotEmpty))
        .toList();
    if (rows.isEmpty) return (cards: const [], invalid: 0);

    final header = rows.first.map((cell) {
      final name = cell.trim().toLowerCase();
      return _headerAliases[name] ?? name;
    }).toList();
    final hasHeader = header.contains('word') && header.contains('meaning');
    if (!hasHeader && rows.every((row) => row.length < 2)) {
      throw const FormatException('Missing word and meaning columns');
    }
    final columns = hasHeader ? header : const ['word', 'meaning', 'type', 'topic', 'example'];

    final cards = <BackupCard>[];
    var invalid = 0;
    for (var row in hasHeader ? rows.skip(1) : rows) {
      if (!hasHeader &&
          row.length > 2 &&
          row[2].trim().isNotEmpty &&
          !_typeAliases.containsKey(row[2].trim().toLowerCase())) {
        // "run,chạy, điều hành": dấu phẩy nằm trong nghĩa, không phải cột mới.
        row = [row[0], row.skip(1).map((c) => c.trim()).join(', ')];
      }
      String cell(String column) {
        final i = columns.indexOf(column);
        return i >= 0 && i < row.length ? row[i].trim() : '';
      }

      if (cell('word').isEmpty || cell('meaning').isEmpty) {
        invalid++;
        continue;
      }
      final type = cell('type').toLowerCase();
      cards.add(BackupCard(
        word: cell('word'),
        meaning: cell('meaning'),
        type: type.isEmpty ? null : _typeAliases[type] ?? 'other',
        topic: cell('topic').isEmpty ? null : cell('topic'),
        topicColor: RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(cell('topic_color'))
            ? cell('topic_color')
            : null,
        ipa: cell('ipa'),
        example: cell('example'),
        audioPath: cell('audio'),
        createdAt: _timestamp(cell('created_at')),
        nextReviewTs: _timestamp(cell('next_review_ts')),
        intervalDays: min(_positive(cell('interval_days')) ?? 0, SrsScheduler.maxIntervalDays),
        // Excel tiếng Việt lưu lại số thập phân bằng dấu phẩy.
        easinessFactor: (double.tryParse(cell('easiness_factor').replaceAll(',', '.')) ??
                SrsScheduler.maxEasiness)
            .clamp(SrsScheduler.minEasiness, SrsScheduler.maxEasiness)
            .toDouble(),
        streak: _positive(cell('streak')) ?? 0,
        reviews: [
          for (final m in RegExp(r'\b([0-5])@(\d{1,11})\b').allMatches(cell('reviews')))
            (rating: int.parse(m[1]!), ts: int.parse(m[2]!)),
        ],
        sentences: [
          for (final m in RegExp(r'^(\d{1,11})@(.+?)\s*$', multiLine: true).allMatches(cell('sentences')))
            (ts: int.parse(m[1]!), text: m[2]!),
        ],
      ));
    }
    return (cards: cards, invalid: invalid);
  }

  /// Giây cuối cùng của năm 9999, mốc lớn nhất SQLite đọc được.
  static const maxTimestamp = 253402300799;

  /// Thời điểm tính bằng giây. App khác hay ghi bằng mili giây thì đổi lại; số
  /// không thể là ngày tháng thì bỏ qua.
  static int? _timestamp(String value) {
    var number = _positive(value);
    if (number != null && number > maxTimestamp) number ~/= 1000;
    return number != null && number <= maxTimestamp ? number : null;
  }

  static int? _positive(String value) {
    final number = int.tryParse(value);
    return number != null && number > 0 ? number : null;
  }

  static String _quote(String value) => value.contains(RegExp(r'[",;\t\r\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;

  /// Ký tự ngăn cách là ký tự đầu tiên gặp được ngoài dấu nháy: từ tiếng Anh ở
  /// cột đầu hầu như không chứa các ký tự này, còn nghĩa thì có.
  static String _detectDelimiter(String text) {
    var inQuotes = false;
    for (final char in text.split('')) {
      if (char == '"') inQuotes = !inQuotes;
      if (!inQuotes && (char == ',' || char == ';' || char == '\t')) return char;
    }
    return ',';
  }

  static List<List<String>> _parse(String text, String delimiter) {
    final rows = <List<String>>[];
    var row = <String>[];
    var cell = StringBuffer();
    var inQuotes = false;

    void endCell() {
      row.add(cell.toString());
      cell = StringBuffer();
    }

    void endRow() {
      endCell();
      rows.add(row);
      row = [];
    }

    for (var i = 0; i < text.length; i++) {
      final char = text[i];
      if (inQuotes) {
        if (char != '"') {
          cell.write(char);
        } else if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else if (char == '"' && cell.isEmpty) {
        inQuotes = true;
      } else if (char == delimiter) {
        endCell();
      } else if (char == '\n' || char == '\r') {
        if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        endRow();
      } else {
        cell.write(char);
      }
    }
    if (inQuotes) throw const FormatException('Unclosed quote');
    if (cell.isNotEmpty || row.isNotEmpty) endRow();
    return rows;
  }
}
