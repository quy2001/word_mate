import 'dart:math';

/// Giới hạn số từ chưa học lần nào được đưa vào lượt ôn mỗi ngày, để nhập một
/// danh sách dài không dồn hết vào một hôm.
class NewWordQuota {
  /// Số từ chưa học lần nào.
  final int waiting;

  /// Số từ đã học lần đầu trong hôm nay.
  final int startedToday;

  /// Số từ mới tối đa mỗi ngày, bằng mục tiêu ngày.
  final int perDay;

  const NewWordQuota({this.waiting = 0, this.startedToday = 0, required this.perDay});

  /// Số từ mới còn được học hôm nay.
  int get today => min(waiting, max(0, perDay - startedToday));

  /// Số từ mới để dành cho những ngày sau.
  int get later => waiting - today;
}
