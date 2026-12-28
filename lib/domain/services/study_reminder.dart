import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:word_mate/core/utils/notification_service.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/repositories/home_repository.dart';
import 'package:word_mate/domain/services/reminder_planner.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Nhắc học hằng ngày: lưu cài đặt và giữ lịch thông báo khớp với dữ liệu học.
class StudyReminder {
  final AppSettingsRepository _settings;
  final HomeRepository _home;
  final NotificationService _notifications;
  Future<void> _queue = Future.value();

  StudyReminder(this._settings, this._home, this._notifications);

  /// Phút trong ngày (20:00 = 1200), null nếu đang tắt.
  Future<int?> getTime() => _settings.getReminderMinute();

  Future<bool> hasPermission() => _notifications.hasPermission();

  /// Trả về false nếu người dùng không cho phép gửi thông báo.
  Future<bool> enable(int minuteOfDay) async {
    if (!await _notifications.requestPermission()) return false;
    await _settings.saveReminderMinute(minuteOfDay);
    await _enqueue();
    return true;
  }

  Future<void> disable() async {
    await _settings.saveReminderMinute(null);
    await _enqueue();
  }

  /// Gọi khi mở app và khi rời app, để số từ cần ôn trong thông báo luôn đúng.
  Future<void> sync() async {
    try {
      if (await getTime() == null) return;
      await _enqueue();
    } catch (e) {
      debugPrint('Reminder sync error: $e');
    }
  }

  /// Chạy lần lượt, để bật/tắt nhanh liên tiếp không để sót thông báo cũ.
  Future<void> _enqueue() {
    final run = _queue.then((_) => _reschedule());
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _reschedule() async {
    final minute = await _settings.getReminderMinute();
    final plan = minute == null
        ? const <PlannedReminder>[]
        : ReminderPlanner.plan(
            now: DateTime.now(),
            minuteOfDay: minute,
            dueTimestamps: await _home.getReviewTimestamps(),
            newWords: await _home.getNewWordQuota(),
            studiedToday: await _home.hasStudiedToday(),
          );
    final l10n = lookupAppLocalizations(Locale(await _settings.getLocale() ?? 'vi'));

    final days = {for (final p in plan) p.day};
    for (var day = 0; day < ReminderPlanner.horizonDays; day++) {
      if (!days.contains(day)) await _notifications.cancel(day);
    }
    for (final p in plan) {
      await _notifications.schedule(
        id: p.day,
        time: p.time,
        title: l10n.reminderTitle,
        body: p.dueCount > 0 ? l10n.reminderDue(p.dueCount) : l10n.reminderNoDue,
        channelName: l10n.dailyReminder,
      );
    }
  }
}
