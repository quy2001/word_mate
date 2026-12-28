/// Việc đã làm hôm nay và trong tuần, cho các widget trên trang chủ.
class TodayActivity {
  /// Vài từ đã ôn hôm nay, mới nhất trước; không gồm từ lại đến hạn.
  final List<Map<String, dynamic>> doneWords;

  /// Tổng số từ đã ôn hôm nay, có thể nhiều hơn [doneWords].
  final int doneCount;
  final int addedCount;
  final int reviewsToday;
  final int totalReviews;

  /// Số lượt ôn của 7 ngày gần nhất, cũ nhất trước, cuối là hôm nay.
  final List<({DateTime day, int count})> week;

  const TodayActivity({
    this.doneWords = const [],
    this.doneCount = 0,
    this.addedCount = 0,
    this.reviewsToday = 0,
    this.totalReviews = 0,
    this.week = const [],
  });
}
