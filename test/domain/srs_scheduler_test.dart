import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';

void main() {
  group('hạn ôn tính theo ngày', () {
    int at(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

    test('ôn buổi tối thì từ sáng hôm đến hạn đã ôn được', () {
      final due = SrsScheduler.nextReviewTs(DateTime(2026, 12, 31, 21, 30), 1);
      expect(due, at(DateTime(2027, 1, 1)));
    });

    test('số ngày còn lại đếm theo lịch, không theo 24 giờ', () {
      final now = DateTime(2026, 5, 10, 21);
      expect(SrsScheduler.daysUntil(now, at(DateTime(2026, 5, 9))), 0);
      expect(SrsScheduler.daysUntil(now, at(DateTime(2026, 5, 10, 8))), 0);
      expect(SrsScheduler.daysUntil(now, at(DateTime(2026, 5, 11))), 1);
      expect(SrsScheduler.daysUntil(now, at(DateTime(2026, 5, 12))), 2);
    });
  });

  test('nhớ liên tục: khoảng cách ôn tăng 1, 6, 15 ngày', () {
    var s = const SrsState();
    final intervals = <int>[];
    for (var i = 0; i < 3; i++) {
      s = SrsScheduler.next(s, SrsScheduler.ratingKnown);
      intervals.add(s.intervalDays);
    }
    expect(intervals, [1, 6, 15]);
    expect(s.easinessFactor, 2.5);
  });

  test('quên: đặt lại chuỗi, và hệ số dễ hồi lại khi nhớ', () {
    var s = SrsScheduler.next(
      const SrsState(streak: 4, intervalDays: 38),
      SrsScheduler.ratingUnknown,
    );
    expect((s.streak, s.intervalDays), (0, 1));
    expect(s.easinessFactor, closeTo(2.3, 1e-9));
    s = SrsScheduler.next(s, SrsScheduler.ratingKnown);
    s = SrsScheduler.next(s, SrsScheduler.ratingKnown);
    expect(s.easinessFactor, closeTo(2.5, 1e-9));
  });

  test('hệ số dễ không xuống dưới 1.3', () {
    var s = const SrsState();
    for (var i = 0; i < 20; i++) {
      s = SrsScheduler.next(s, SrsScheduler.ratingUnknown);
    }
    expect(s.easinessFactor, 1.3);
  });

  test('mức độ ghi nhớ: từ mới 0%, tăng dần tới 100%', () {
    int level(int streak, int days) =>
        SrsScheduler.memoryLevel(streak: streak, intervalDays: days);
    expect(level(0, 0), 0);
    expect(level(0, 1), 0);
    expect(level(1, 1), lessThan(level(2, 6)));
    expect(level(2, 6), lessThan(level(3, 15)));
    expect(level(9, 400), 100);
  });
}
