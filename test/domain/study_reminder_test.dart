import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/app_settings_dao.dart';
import 'package:word_mate/data/repositories/app_settings_repository_impl.dart';
import 'package:word_mate/data/repositories/home_repository_impl.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/services/reminder_planner.dart';
import 'package:word_mate/domain/services/study_reminder.dart';

import '../helpers/test_database.dart';

void main() {
  group('ReminderPlanner', () {
    final now = DateTime(2026, 12, 27, 9);
    int ts(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

    test('đếm đúng số từ đến hạn của từng ngày, qua cả năm mới', () {
      final plan = ReminderPlanner.plan(
        now: now, minuteOfDay: 20 * 60 + 30, studiedToday: false,
        newWords: const NewWordQuota(perDay: 10),
        dueTimestamps: [0, ts(DateTime(2026, 12, 28, 20)), ts(DateTime(2027, 1, 2, 23))]);
      expect(plan, hasLength(30));
      expect(plan.first, (day: 0, time: DateTime(2026, 12, 27, 20, 30), dueCount: 1));
      expect(plan[1].dueCount, 2);
      expect(plan[6].time, DateTime(2027, 1, 2, 20, 30));
      expect((plan[6].dueCount, plan[7].dueCount), (2, 3));
    });

    test('từ mới chỉ tính tối đa bằng giới hạn mỗi ngày', () {
      final plan = ReminderPlanner.plan(
        now: now, minuteOfDay: 20 * 60, studiedToday: true, dueTimestamps: [0],
        newWords: const NewWordQuota(waiting: 500, startedToday: 7, perDay: 10));
      expect((plan[0].dueCount, plan[1].dueCount), (4, 11));
    });

    test('bỏ hôm nay nếu đã qua giờ, hoặc đã học và hết từ cần ôn', () {
      List<PlannedReminder> plan(int minute, List<int> due) => ReminderPlanner.plan(
          now: now, minuteOfDay: minute, dueTimestamps: due, studiedToday: true,
          newWords: const NewWordQuota(perDay: 10));
      expect(plan(8 * 60, [0]).first.day, 1);
      expect(plan(20 * 60, []).first.day, 1);
      expect(plan(20 * 60, [0]).first.day, 0);
    });
  });

  group('StudyReminder', () {
    late TestDatabase db;
    late FakeNotifications notifications;
    late StudyReminder reminder;
    useTestDatabase((d) {
      db = d;
      notifications = FakeNotifications();
      reminder = StudyReminder(AppSettingsRepositoryImpl(AppSettingsDao(d.app)),
          HomeRepositoryImpl(d.homeDao), notifications);
    });

    test('bật thì lên lịch, học xong thì cập nhật số từ, tắt thì xoá hết', () async {
      final id = await db.cards.addCard(word: 'cat', meaning: 'mèo');
      expect(await reminder.enable(1439), isTrue);
      expect(await reminder.getTime(), 1439);
      expect(notifications.scheduled[0], 'Có 1 từ đang chờ bạn ôn.');

      await db.cards.reviewCard(cardId: id, rating: 5);
      await reminder.sync();
      expect(notifications.scheduled.containsKey(0), isFalse);
      expect(notifications.scheduled[1], 'Có 1 từ đang chờ bạn ôn.');

      await reminder.disable();
      expect(notifications.scheduled, isEmpty);
      expect(await reminder.getTime(), isNull);
      await reminder.sync();
      expect(notifications.scheduled, isEmpty);
    });

    test('bị từ chối quyền thì không lưu là đang bật', () async {
      notifications.isAllowed = false;
      expect(await reminder.enable(1200), isFalse);
      expect(await reminder.getTime(), isNull);
      expect(notifications.scheduled, isEmpty);
    });
  });
}
