/// Các giao diện của app. [classic] là giao diện gốc.
enum AppStyle {
  classic,
  terrace,
  bay,
  oldTown,
  riverNight;

  /// Có cảnh minh hoạ ở đầu trang chủ.
  bool get hasScene => this != classic;

  static const scenes = [terrace, bay, oldTown, riverNight];

  /// Tên đã lưu trên máy của các tranh ở bản trước, nay là tranh cùng buổi.
  static const _oldNames = {'garden': terrace, 'pond': bay, 'paper': oldTown, 'night': riverNight};

  static AppStyle parse(String? name) => values.asNameMap()[name] ?? _oldNames[name] ?? classic;

  /// Giao diện theo giờ trong ngày: sáng, trưa, chiều, tối.
  static AppStyle at(DateTime time) =>
      clock.entries.lastWhere((e) => e.key <= time.hour, orElse: () => clock.entries.last).value;

  /// Giờ bắt đầu của mỗi buổi. Trước giờ đầu tiên vẫn là buổi tối hôm trước.
  static const clock = {5: terrace, 11: bay, 15: oldTown, 19: riverNight};

  /// Lần đổi giao diện theo giờ kế tiếp.
  static DateTime nextChange(DateTime now) {
    for (final hour in clock.keys) {
      if (now.hour < hour) return DateTime(now.year, now.month, now.day, hour);
    }
    return DateTime(now.year, now.month, now.day + 1, clock.keys.first);
  }
}
