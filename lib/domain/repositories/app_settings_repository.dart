abstract class AppSettingsRepository {
  Future<void> saveAvatar(String avatarPath);
  Future<void> saveNickname(String nickname);
  Future<void> saveDailyGoal(int goal);
  Future<String?> getAvatar();
  Future<String?> getNickname();
  Future<int?> getDailyGoal();
  Future<void> saveLocale(String languageCode);
  Future<String?> getLocale();

  /// Tên giao diện đang chọn, null là chưa chọn.
  Future<void> saveAppStyle(String style);
  Future<String?> getAppStyle();

  /// Thứ tự widget trang chủ. Giao diện gốc và các giao diện có cảnh lưu riêng.
  Future<void> saveHomeLayout(String layout, {required bool scene});
  Future<String?> getHomeLayout({required bool scene});

  /// Giờ nhắc học tính bằng phút trong ngày, null là tắt.
  Future<void> saveReminderMinute(int? minute);
  Future<int?> getReminderMinute();
}
