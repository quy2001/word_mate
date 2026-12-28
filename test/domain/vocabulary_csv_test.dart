import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/entities/backup_card.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';
import 'package:word_mate/domain/services/vocabulary_csv.dart';

void main() {
  List<BackupCard> decode(String text) => VocabularyCsv.decode(utf8.encode(text)).cards;

  test('xuất rồi đọc lại giữ nguyên nội dung có dấu phẩy, nháy, xuống dòng', () {
    final bytes = VocabularyCsv.encode(const [
      BackupCard(
        word: 'run', meaning: 'chạy; "điều hành",\nvận hành', type: 'verb', topic: 'Công việc',
        topicColor: '#338BFF', ipa: '/rʌn/', example: 'Run, run!', audioPath: 'https://a/b.mp3',
        createdAt: 1700000000, nextReviewTs: 1700500000, intervalDays: 6, easinessFactor: 2.3,
        streak: 2, reviews: [(ts: 1700000100, rating: 5), (ts: 1700000200, rating: 1)],
      ),
    ]);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final c = VocabularyCsv.decode(bytes).cards.single;
    expect((c.word, c.meaning, c.type, c.topic), ('run', 'chạy; "điều hành",\nvận hành', 'verb', 'Công việc'));
    expect((c.ipa, c.example, c.audioPath, c.topicColor), ('/rʌn/', 'Run, run!', 'https://a/b.mp3', '#338BFF'));
    expect((c.createdAt, c.nextReviewTs, c.intervalDays, c.easinessFactor, c.streak),
        (1700000000, 1700500000, 6, 2.3, 2));
    expect(c.reviews, [(ts: 1700000100, rating: 5), (ts: 1700000200, rating: 1)]);
  });

  test('đọc file Excel tiếng Việt: dấu chấm phẩy, tiêu đề tiếng Việt, số có dấu phẩy', () {
    final c = decode('Nghĩa;Từ;Loại từ;easiness_factor\r\nmèo;cat;Danh từ;1,8\r\n').single;
    expect((c.word, c.meaning, c.type, c.easinessFactor), ('cat', 'mèo', 'noun', 1.8));
  });

  test('đọc danh sách không có tiêu đề, nghĩa chứa dấu ngăn cách khác', () {
    expect(decode('run,chạy; điều hành\ncat,mèo, con mèo\ndog,chó,noun').map((c) => (c.word, c.meaning, c.type)),
        [('run', 'chạy; điều hành', null), ('cat', 'mèo, con mèo', null), ('dog', 'chó', 'noun')]);
    expect(decode('cat\tmèo, con mèo').single.meaning, 'mèo, con mèo');
  });

  test('dòng thiếu nghĩa bị đếm là lỗi, dòng trống bị bỏ qua', () {
    final r = VocabularyCsv.decode(utf8.encode('word,meaning\ncat,\n\n,\ndog,chó\n'));
    expect((r.cards.length, r.invalid), (1, 1));
  });

  test('file không hợp lệ thì báo lỗi', () {
    for (final bytes in [
      [0xFF, 0xD8, 0xFF, 0xE0],
      [0x50, 0x4B, 0x03, 0x04, 0x00, 0x00],
      utf8.encode('chỉ có một cột\nthêm dòng nữa'),
      utf8.encode('word,meaning\n"cat,mèo'),
    ]) {
      expect(() => VocabularyCsv.decode(bytes), throwsFormatException);
    }
  });

  test('giá trị tiến độ sai không làm hỏng dữ liệu', () {
    final c = decode('word,meaning,streak,interval_days,easiness_factor,created_at,topic_color,reviews\n'
            'cat,mèo,-3,abc,99,-1,red,9@1 5@xx')
        .single;
    expect((c.streak, c.intervalDays, c.easinessFactor, c.createdAt, c.topicColor), (0, 0, 2.5, null, null));
    expect(c.reviews, isEmpty);
  });

  test('ngày tính bằng mili giây được đổi về giây, ngày vô lý thì bỏ', () {
    final c = decode('word,meaning,created_at,next_review_ts,interval_days\n'
            'cat,mèo,1735200000000,17352000000000000,999999999999')
        .single;
    expect((c.createdAt, c.nextReviewTs, c.intervalDays), (1735200000, null, SrsScheduler.maxIntervalDays));
  });
}
