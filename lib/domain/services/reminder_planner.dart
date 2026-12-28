import 'dart:math';

import 'package:word_mate/domain/entities/new_word_quota.dart';

/// Một lần nhắc: [day] là số ngày kể từ hôm nay, [dueCount] là số từ sẽ đến hạn
/// lúc đó.
typedef PlannedReminder = ({int day, DateTime time, int dueCount});

class ReminderPlanner {
  /// Số ngày lên lịch trước (iOS chỉ giữ tối đa 64 thông báo).
  static const horizonDays = 30;

  /// Lên lịch cho từng ngày thay vì một thông báo lặp lại, để nội dung nói đúng
  /// số từ cần ôn. Hôm nay đã học và không còn từ đến hạn thì không nhắc nữa.
  static List<PlannedReminder> plan({
    required DateTime now,
    required int minuteOfDay,
    required List<int> dueTimestamps,
    required NewWordQuota newWords,
    required bool studiedToday,
  }) {
    final plan = <PlannedReminder>[];
    for (var day = 0; day < horizonDays; day++) {
      final time = DateTime(now.year, now.month, now.day + day, minuteOfDay ~/ 60, minuteOfDay % 60);
      if (!time.isAfter(now)) continue;
      final ts = time.millisecondsSinceEpoch ~/ 1000;
      final newCount = day == 0 ? newWords.today : min(newWords.waiting, newWords.perDay);
      final dueCount = dueTimestamps.where((due) => due <= ts).length + newCount;
      if (day == 0 && dueCount == 0 && studiedToday) continue;
      plan.add((day: day, time: time, dueCount: dueCount));
    }
    return plan;
  }
}
