/// Các giao diện của app. [classic] là giao diện gốc.
enum AppStyle {
  classic,
  garden,
  pond,
  paper,
  night;

  /// Có cảnh minh hoạ ở đầu trang chủ.
  bool get hasScene => this != classic;

  static const scenes = [garden, pond, paper, night];

  /// Giao diện theo giờ trong ngày: sáng, trưa, chiều, tối.
  static AppStyle at(DateTime time) =>
      clock.entries.lastWhere((e) => e.key <= time.hour, orElse: () => clock.entries.last).value;

  /// Giờ bắt đầu của mỗi buổi. Trước giờ đầu tiên vẫn là buổi tối hôm trước.
  static const clock = {5: garden, 11: pond, 15: paper, 19: night};

  /// Lần đổi giao diện theo giờ kế tiếp.
  static DateTime nextChange(DateTime now) {
    for (final hour in clock.keys) {
      if (now.hour < hour) return DateTime(now.year, now.month, now.day, hour);
    }
    return DateTime(now.year, now.month, now.day + 1, clock.keys.first);
  }
}
