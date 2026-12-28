import 'dart:math';

/// Trạng thái lịch ôn của một thẻ.
class SrsState {
  final int streak;
  final int intervalDays;
  final double easinessFactor;

  const SrsState({
    this.streak = 0,
    this.intervalDays = 0,
    this.easinessFactor = SrsScheduler.maxEasiness,
  });
}

/// Thuật toán SM-2, điều chỉnh cho giao diện chỉ có 2 lựa chọn (nhớ / chưa nhớ).
class SrsScheduler {
  SrsScheduler._();

  static const double minEasiness = 1.3;
  static const double maxEasiness = 2.5;

  /// Mức giảm hệ số dễ mỗi lần quên. Công thức SM-2 gốc trừ tới 0.54 cho
  /// rating 1, khiến thẻ rơi xuống mức tối thiểu chỉ sau vài lần quên.
  static const double lapsePenalty = 0.2;

  /// Khoảng cách ôn dài nhất. Không giới hạn thì hạn ôn có thể vượt quá mức mà
  /// máy biểu diễn được.
  static const int maxIntervalDays = 36500;

  static const int ratingKnown = 5;

  /// Nhận ra đúng giữa các lựa chọn, dễ hơn tự nhớ ra.
  static const int ratingRecognized = 4;
  static const int ratingUnknown = 1;

  /// Khoảng cách ôn (ngày) được coi là đã ghi nhớ hoàn toàn.
  static const int _fullMemoryIntervalDays = 90;

  static SrsState next(SrsState current, int rating) {
    if (rating < 3) {
      return SrsState(
        streak: 0,
        intervalDays: 1,
        easinessFactor:
            _clampEasiness(current.easinessFactor - lapsePenalty),
      );
    }

    final int interval;
    if (current.streak == 0) {
      interval = 1;
    } else if (current.streak == 1) {
      interval = 6;
    } else {
      interval = max(
        current.intervalDays + 1,
        (current.intervalDays * current.easinessFactor).round(),
      );
    }

    final miss = 5 - rating;
    return SrsState(
      streak: current.streak + 1,
      intervalDays: min(interval, maxIntervalDays),
      easinessFactor: _clampEasiness(
        current.easinessFactor + 0.1 - miss * (0.08 + miss * 0.02),
      ),
    );
  }

  /// Thời điểm đến hạn (giây): đầu ngày, sau [intervalDays] ngày.
  ///
  /// Tính theo ngày chứ không theo đúng 24 giờ, để ôn lúc 21:00 hôm nay thì cả
  /// ngày mai đều ôn được, không phải chờ tới 21:00.
  static int nextReviewTs(DateTime now, int intervalDays) =>
      DateTime(now.year, now.month, now.day + intervalDays).millisecondsSinceEpoch ~/ 1000;

  /// Số ngày (theo lịch) còn lại tới hạn ôn, 0 nếu đã đến hạn.
  static int daysUntil(DateTime now, int nextReviewTs) {
    final due = DateTime.fromMillisecondsSinceEpoch(nextReviewTs * 1000);
    final days = DateTime.utc(due.year, due.month, due.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    return max(0, days);
  }

  /// Mức độ ghi nhớ (0-100), tính theo khoảng cách ôn hiện tại.
  /// Thẻ mới hoặc vừa quên = 0.
  static int memoryLevel({required int streak, required int intervalDays}) {
    if (streak <= 0 || intervalDays <= 0) return 0;
    final level = log(1 + intervalDays) / log(1 + _fullMemoryIntervalDays);
    return (level.clamp(0.0, 1.0) * 100).round();
  }

  static double _clampEasiness(double value) =>
      value.clamp(minEasiness, maxEasiness).toDouble();
}
