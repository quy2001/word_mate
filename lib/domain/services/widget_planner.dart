import 'dart:math';

import 'package:word_mate/domain/entities/new_word_quota.dart';

/// Số liệu của một ngày trên widget ngoài màn hình chính.
typedef WidgetDay = ({DateTime day, int learned, int due, int streak});

/// Tính trước số liệu cho nhiều ngày, để qua nửa đêm widget vẫn đúng dù người
/// dùng chưa mở app.
class WidgetPlanner {
  static const horizonDays = 14;

  static List<WidgetDay> plan({
    required DateTime now,
    required List<int> dueTimestamps,
    required NewWordQuota newWords,
    required int streak,
    required bool studiedToday,
  }) {
    // Chuỗi ngày còn giữ tới hết ngày sau lần học gần nhất
    final lastStreakDay = studiedToday ? 1 : 0;
    return [
      for (var i = 0; i < horizonDays; i++)
        () {
          final day = DateTime(now.year, now.month, now.day + i);
          final at = (i == 0 ? now : day).millisecondsSinceEpoch ~/ 1000;
          final fresh = i == 0 ? newWords.today : min(newWords.waiting, newWords.perDay);
          return (
            day: day,
            learned: i == 0 ? newWords.startedToday : 0,
            due: dueTimestamps.where((ts) => ts <= at).length + fresh,
            streak: i <= lastStreakDay ? streak : 0,
          );
        }(),
    ];
  }
}
