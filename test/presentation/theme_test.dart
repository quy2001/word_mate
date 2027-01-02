import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/app_settings_dao.dart';
import 'package:word_mate/data/repositories/app_settings_repository_impl.dart';
import 'package:word_mate/domain/entities/tree_growth.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';

import '../helpers/test_database.dart';

double _contrast(Color text, Color surface) {
  final a = Color.alphaBlend(text, surface).computeLuminance();
  final b = surface.computeLuminance();
  return (max(a, b) + 0.05) / (min(a, b) + 0.05);
}

void main() {
  group('màu chữ đủ tương phản', () {
    for (final style in AppStyle.scenes) {
      test(style.name, () {
        final p = AppPalette.of(style);
        final surfaces = {'thẻ': p.card(0.08), 'bảng': p.sheet, for (final (i, c) in p.background.indexed) 'nền $i': c};
        for (final MapEntry(key: name, value: surface) in surfaces.entries) {
          for (final (label, color) in [
            ('chữ', p.ink),
            ('chữ phụ', p.ink.withValues(alpha: 0.65)),
            ('nhấn', p.accentInk),
            ('đúng', p.positive),
            ('cảnh báo', p.warning),
            ('lỗi', p.dangerText),
          ]) {
            expect(_contrast(color, surface), greaterThanOrEqualTo(4.5), reason: '$label trên $name');
          }
        }
        expect(_contrast(p.onAccent, p.accentStrong), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.onAccent, p.accent), greaterThanOrEqualTo(4));
      });
    }
  });

  test('giao diện theo giờ và lần đổi kế tiếp', () {
    DateTime at(int h, [int m = 0]) => DateTime(2026, 5, 31, h, m);
    expect([0, 4, 5, 10, 11, 14, 15, 18, 19, 23].map((h) => AppStyle.at(at(h)).name), [
      'riverNight', 'riverNight', 'terrace', 'terrace', 'bay', 'bay', 'oldTown', 'oldTown', 'riverNight', 'riverNight',
    ]);
    expect(AppStyle.nextChange(at(4, 59)), at(5));
    expect(AppStyle.nextChange(at(11)), at(15));
    expect(AppStyle.nextChange(at(19)), DateTime(2026, 6, 1, 5));
  });

  test('cây lên cấp theo số lượt ôn', () {
    (int, int) of(int reviews) => (TreeGrowth.fromReviews(reviews).level, TreeGrowth.fromReviews(reviews).xp);
    expect(of(0), (1, 0));
    expect(of(9), (1, 90));
    expect(of(10), (2, 0));
    expect(of(30), (3, 0));
    expect(of(31), (3, 10));
  });

  group('sắp xếp widget', () {
    test('mặc định của giao diện gốc giữ nguyên 4 thẻ cũ', () {
      expect(HomeLayout.classicDefault.visible, [
        HomeWidgetType.greeting, HomeWidgetType.review, HomeWidgetType.practice, HomeWidgetType.goal, HomeWidgetType.stats,
      ]);
    });

    test('mọi widget đều có trong hai mặc định', () {
      for (final layout in [HomeLayout.classicDefault, HomeLayout.sceneDefault]) {
        expect(layout.order.toSet(), HomeWidgetType.values.toSet());
        expect(HomeLayout.decode(layout.encode(), scene: false), layout);
      }
    });

    test('đọc được dữ liệu lạ, trùng, thiếu', () {
      final layout = HomeLayout.decode('tree,-goal,xyz,tree', scene: true);
      expect(layout.order.where((w) => w != HomeWidgetType.practice).take(2), [HomeWidgetType.tree, HomeWidgetType.goal]);
      expect(layout.order, hasLength(HomeWidgetType.values.length));
      expect(layout.visible.toSet(), {HomeWidgetType.tree, HomeWidgetType.practice});
      // Người đang dùng bản cũ vẫn thấy phần luyện tập, đã tắt thì giữ tắt
      expect(HomeLayout.decode('greeting,review,goal', scene: false).visible,
          [HomeWidgetType.greeting, HomeWidgetType.review, HomeWidgetType.practice, HomeWidgetType.goal]);
      expect(HomeLayout.decode('review,-practice', scene: false).visible, [HomeWidgetType.review]);
      expect(HomeLayout.decode('', scene: true), HomeLayout.sceneDefault);
      expect(HomeLayout.decode(null, scene: false), HomeLayout.classicDefault);
    });
  });

  group('lưu lựa chọn', () {
    late TestDatabase db;
    useTestDatabase((d) => db = d);
    var now = DateTime(2026, 5, 31, 8);
    Future<AppearanceCubit> open() async {
      final cubit = AppearanceCubit(AppSettingsRepositoryImpl(AppSettingsDao(db.app)), now: () => now);
      await cubit.load();
      return cubit;
    }

    test('chưa chọn gì thì là giao diện gốc', () async {
      expect((await open()).state, const AppearanceState());
    });

    test('mở lại app vẫn giữ giao diện, bố cục hai loại lưu riêng', () async {
      final cubit = await open();
      await cubit.toggleWidget(HomeWidgetType.stats);
      await cubit.selectStyle(AppStyle.bay);
      await cubit.moveWidget(0, 2);
      final state = (await open()).state;
      expect(state, cubit.state);
      expect(state.style, AppStyle.bay);
      expect(state.classicLayout.hidden, contains(HomeWidgetType.stats));
      expect(state.sceneLayout.order[2], HomeWidgetType.words);
      await cubit.resetLayout();
      expect((await open()).state.sceneLayout, HomeLayout.sceneDefault);
      expect((await open()).state.classicLayout.hidden, contains(HomeWidgetType.stats));
    });

    test('đang chọn tranh của bản cũ thì chuyển sang tranh cùng buổi', () async {
      final settings = AppSettingsRepositoryImpl(AppSettingsDao(db.app));
      for (final (old, style) in [('garden', AppStyle.terrace), ('pond', AppStyle.bay), ('paper', AppStyle.oldTown), ('night', AppStyle.riverNight)]) {
        await settings.saveAppStyle(old);
        expect((await open()).state.style, style);
      }
    });

    test('tự đổi theo giờ, chọn tay thì tắt', () async {
      now = DateTime(2026, 5, 31, 8);
      final cubit = await open();
      await cubit.setFollowsClock(true);
      expect(cubit.state.style, AppStyle.terrace);
      now = DateTime(2026, 5, 31, 20);
      cubit.refreshClock();
      expect(cubit.state.style, AppStyle.riverNight);
      expect((await open()).state.followsClock, isTrue);
      await cubit.selectStyle(AppStyle.oldTown);
      cubit.refreshClock();
      expect(cubit.state.style, AppStyle.oldTown);
      expect((await open()).state.followsClock, isFalse);
    });
  });
}
