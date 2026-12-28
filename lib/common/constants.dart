class Constants {
  static const double kDesignWidth = 375.0;
  static const double kDesignHeight = 812.0;

  static const List<int> dailyGoalOptions = [5, 10, 20, 30, 50];
  static const int maxDailyGoal = 100;
  static const int defaultDailyGoal = 10;
  static const int defaultReminderMinute = 20 * 60;

  // App Settings Keys
  static const String keyNickname = 'nickname';
  static const String keyAvatar = 'avatar';
  static const String keyDailyGoal = 'daily_goal';
  static const String keyLocale = 'locale';
  static const String keyAppStyle = 'app_style';
  static const String keyHomeLayoutClassic = 'home_layout_classic';
  static const String keyHomeLayoutScene = 'home_layout_scene';
  static const String keyReminderMinute = 'reminder_minute';
}
