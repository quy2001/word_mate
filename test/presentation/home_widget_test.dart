import 'dart:io';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/app_settings_dao.dart';
import 'package:word_mate/data/repositories/app_settings_repository_impl.dart';
import 'package:word_mate/data/repositories/home_repository_impl.dart';
import 'package:word_mate/domain/entities/new_word_quota.dart';
import 'package:word_mate/domain/services/widget_planner.dart';
import 'package:word_mate/presentation/home_widget/home_widget_sync.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_bloc.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_event.dart';

import '../helpers/test_database.dart';

void main() {
  group('WidgetPlanner', () {
    final now = DateTime(2026, 12, 30, 9);
    List<WidgetDay> plan({bool studied = true}) => WidgetPlanner.plan(
          now: now,
          dueTimestamps: [0, DateTime(2027, 1, 1).millisecondsSinceEpoch ~/ 1000],
          newWords: const NewWordQuota(waiting: 50, startedToday: 4, perDay: 10),
          streak: 5,
          studiedToday: studied,
        );

    test('sang ngày mới thì đếm lại từ đầu và cộng thêm từ đến hạn, qua cả năm mới', () {
      final days = plan();
      expect(days, hasLength(WidgetPlanner.horizonDays));
      expect(days[0], (day: DateTime(2026, 12, 30), learned: 4, due: 1 + 6, streak: 5));
      expect(days[1], (day: DateTime(2026, 12, 31), learned: 0, due: 1 + 10, streak: 5));
      expect(days[2], (day: DateTime(2027), learned: 0, due: 2 + 10, streak: 0));
    });

    test('hôm nay chưa học thì ngày mai mất chuỗi', () {
      expect(plan(studied: false).take(2).map((d) => d.streak), [5, 0]);
    });
  });

  group('HomeWidgetSync', () {
    late TestDatabase db;
    late Directory directory;
    late FakeHomeWidgets widgets;
    late AppSettingsRepositoryImpl settings;
    late AppearanceCubit appearance;
    late HomeWidgetSync sync;
    var canDraw = true;
    useTestDatabase((d) {
      db = d;
      canDraw = true;
      directory = Directory.systemTemp.createTempSync('home_widget');
      widgets = FakeHomeWidgets(path: directory.path);
      settings = AppSettingsRepositoryImpl(AppSettingsDao(d.app));
      appearance = AppearanceCubit(settings);
      sync = HomeWidgetSync(settings, HomeRepositoryImpl(d.homeDao), appearance, widgets,
          canDraw: () => canDraw);
    });
    tearDown(() => directory.deleteSync(recursive: true));

    Set<String> images() => directory.listSync().map((f) => f.uri.pathSegments.last).toSet();
    Set<String> used(Map<String, dynamic> data) => {
          for (final look in data['looks'] as List)
            for (final key in const ['wide', 'wideEmpty', 'tall', 'tallEmpty']) look[key] as String,
        };

    test('gửi số liệu, từ và ảnh; không đổi gì thì không gửi lại', () async {
      final id = await db.cards.addCard(word: 'cat', meaning: 'mèo', type: 'noun');
      await sync.sync();
      var data = widgets.sent.single;
      expect(data['days'][0], containsPair('due', '1 từ cần ôn'));
      expect(data['days'][0], containsPair('action', 'review'));
      expect(data['words'].single, {'id': id, 'word': 'cat', 'ipa': '', 'meaning': 'mèo', 'type': 'Danh từ'});
      expect(images(), used(data));
      // Kích thước nằm ở đầu file PNG
      final png = File('${directory.path}/${data['looks'][0]['wide']}').readAsBytesSync().buffer.asByteData();
      expect((png.getUint32(16), png.getUint32(20)), (560, 340));

      await sync.sync();
      expect(widgets.sent, hasLength(1));

      await db.cards.reviewCard(cardId: id, rating: 5);
      await sync.sync();
      data = widgets.sent.last;
      expect(data['days'][0], containsPair('progress', startsWith('1/')));
      expect(data['days'][0], containsPair('due', 'Đã ôn hết'));
      expect(data['days'][0], containsPair('action', 'home'));
      expect(images(), containsAll(used(data)));
    });

    test('đang rời app thì không vẽ, vẫn cập nhật số với ảnh gần nhất', () async {
      final ids = [for (final w in ['a', 'b', 'c']) await db.cards.addCard(word: w, meaning: w)];
      await db.cards.reviewCard(cardId: ids[0], rating: 5);
      await sync.sync();
      final before = images();

      canDraw = false;
      await db.cards.reviewCard(cardId: ids[1], rating: 5);
      await sync.sync();
      expect(widgets.sent.last['days'][0], containsPair('progress', startsWith('2/')));
      expect(widgets.sent.last['looks'][0]['wide'], startsWith('widget_v3_classic_wide_1_'));
      expect(images(), before);

      // Giao diện mới chưa có ảnh nào thì giữ nguyên widget, mở lại app mới đổi
      await appearance.selectStyle(AppStyle.bay);
      await sync.sync();
      expect(widgets.sent, hasLength(2));
      canDraw = true;
      await sync.sync();
      expect(widgets.sent.last['looks'][0]['wide'], startsWith('widget_v3_bay_wide_2_'));
    });

    test('chưa có từ nào thì mời thêm từ', () async {
      await sync.sync();
      expect(widgets.sent.single['words'], isEmpty);
      expect(widgets.sent.single['days'][0], containsPair('due', 'Thêm từ đầu tiên'));
    });

    test('đổi ngôn ngữ trong app thì chữ trên widget đổi theo', () async {
      await db.cards.addCard(word: 'cat', meaning: 'mèo', type: 'noun');
      await sync.sync();
      Future<void>? synced;
      final bloc = LocaleBloc(settings, onChanged: () => synced = sync.sync());
      bloc.add(ChangeLocaleEvent(const Locale('en')));
      await bloc.stream.first;
      await Future<void>.delayed(Duration.zero);
      await synced;
      expect(widgets.sent.last['days'][0], containsPair('due', '1 to review'));
      expect(widgets.sent.last['words'].single, containsPair('type', 'Noun'));
      await bloc.close();
    });

    test('theo ngôn ngữ và giao diện đang chọn, dọn ảnh không còn dùng', () async {
      await db.cards.addCard(word: 'cat', meaning: 'mèo');
      await sync.sync();
      await settings.saveLocale('en');
      await appearance.selectStyle(AppStyle.bay);
      await sync.sync();
      expect(widgets.sent.last['days'][0], containsPair('due', '1 to review'));
      expect(widgets.sent.last['looks'], hasLength(1));

      await appearance.setFollowsClock(true);
      await sync.sync();
      final looks = widgets.sent.last['looks'] as List;
      expect(looks.map((l) => l['fromHour']), AppStyle.clock.keys);

      await appearance.selectStyle(AppStyle.riverNight);
      await sync.sync();
      await settings.saveLocale('vi');
      await sync.sync();
      expect(images(), used(widgets.sent.last));
    });

    test('máy không cấp chỗ lưu thì bỏ qua', () async {
      final none = FakeHomeWidgets();
      await HomeWidgetSync(settings, HomeRepositoryImpl(db.homeDao), appearance, none, canDraw: () => true).sync();
      expect(none.sent, isEmpty);
    });
  });

  for (final style in AppStyle.values) {
    test('chữ trên widget đủ tương phản: ${style.name}', () {
      final p = AppPalette.of(style);
      final surface = style.hasScene ? p.card(1) : p.sheet;
      for (final color in [p.ink, p.accentLink]) {
        final a = color.computeLuminance(), b = surface.computeLuminance();
        expect((max(a, b) + 0.05) / (min(a, b) + 0.05), greaterThanOrEqualTo(4.5), reason: '$color');
      }
    });
  }

  test('giao diện theo giờ đúng ở các mốc', () {
    AppStyle at(int hour) => AppStyle.at(DateTime(2026, 12, 27, hour));
    expect([0, 4, 5, 10, 11, 14, 15, 18, 19, 23].map(at), [
      AppStyle.riverNight, AppStyle.riverNight, AppStyle.terrace, AppStyle.terrace, AppStyle.bay,
      AppStyle.bay, AppStyle.oldTown, AppStyle.oldTown, AppStyle.riverNight, AppStyle.riverNight,
    ]);
  });
}
