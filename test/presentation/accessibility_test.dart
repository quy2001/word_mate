import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:word_mate/common/constants.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_bloc.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/custom_bottom_nav.dart';
import 'package:word_mate/presentation/widgets/daily_goal/goal_adjuster.dart';
import 'package:word_mate/presentation/widgets/daily_goal/goal_chips.dart';
import 'package:word_mate/presentation/widgets/home/today_tasks_card.dart';
import 'package:word_mate/presentation/widgets/register/avatar_selector.dart';
import 'package:word_mate/presentation/widgets/topics/topic_card.dart';
import 'package:word_mate/gen/assets.gen.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Inter');
    for (final style in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter-$style.ttf').readAsBytesSync())));
    }
    await loader.load();
  });

  Future<void> show(WidgetTester tester, Widget child, {AppStyle style = AppStyle.classic, double textScale = 1}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(375, 812);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(ScreenFit(
      child: MaterialApp(
        theme: AppPalette.of(style).themeData,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Center(child: child)),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('ảnh đại diện có tên và báo ảnh đang chọn', (tester) async {
    final handle = tester.ensureSemantics();
    String? picked;
    await show(
      tester,
      AvatarSelector(
        avatars: [Assets.images.fox.path, Assets.images.octopus.path],
        selectedAvatar: Assets.images.fox.path,
        onAvatarSelected: (path) => picked = path,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Cáo')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    tester.semantics.tap(find.semantics.byLabel('Bạch tuộc'));
    expect(picked, Assets.images.octopus.path);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('nút chỉnh mục tiêu có tên, đủ to', (tester) async {
    final handle = tester.ensureSemantics();
    var goal = 10;
    await show(
      tester,
      Column(children: [
        GoalAdjuster(currentGoal: goal, onDecrease: () => goal--, onIncrease: () => goal++),
        GoalChips(goals: Constants.dailyGoalOptions, selectedGoal: goal, onGoalSelected: (_) {}),
      ]),
    );
    await tester.tap(find.bySemanticsLabel('Tăng mục tiêu'));
    expect(goal, 11);
    await tester.tap(find.bySemanticsLabel('Giảm mục tiêu'));
    expect(goal, 10);
    expect(find.bySemanticsLabel('10'), findsWidgets);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('nút xoá và sửa chủ đề có tên và vùng chạm từ 48', (tester) async {
    final handle = tester.ensureSemantics();
    var deleted = 0, edited = 0;
    await show(
      tester,
      SizedBox(
        width: 160,
        height: 130,
        child: TopicCard(
          name: 'Du lịch',
          wordCount: 3,
          themeColor: Colors.teal,
          isEditMode: true,
          onTap: () {},
          onDelete: () => deleted++,
          onEdit: () => edited++,
        ),
      ),
    );
    // Chạm lệch khỏi dấu X vẫn trúng
    await tester.tapAt(tester.getTopLeft(find.byType(TopicCard)) + const Offset(42, 42));
    expect(deleted, 1);
    await tester.tapAt(tester.getTopRight(find.byType(TopicCard)) + const Offset(-42, 42));
    expect((deleted, edited), (1, 1));
    expect(find.byTooltip('Sửa chủ đề'), findsOneWidget);
    expect(find.byTooltip('Xoá chủ đề'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('thanh điều hướng báo mục đang chọn, chữ máy x$scale vẫn vừa', (tester) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        BlocProvider(create: (_) => BottomNavBloc(), child: const CustomBottomNav()),
        textScale: scale,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSemantics(find.text('Trang chủ')), isSemantics(isButton: true, isSelected: true));
      await tester.tap(find.text('Cài đặt'));
      await tester.pumpAndSettle();
      expect(tester.getSemantics(find.text('Cài đặt')), isSemantics(isButton: true, isSelected: true));
      expect(tester.getSemantics(find.text('Trang chủ')), isSemantics(isSelected: false));
      expect(tester.getSize(find.byIcon(Icons.home_rounded)).height, closeTo(24, 1));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('chưa có từ nào thì không gạch xong việc ôn', (tester) async {
    Widget card({required bool hasWords}) => TodayTasksCard(
          hasWords: hasWords,
          dueLearned: 0,
          learnedToday: 0,
          dailyGoal: 10,
          newWordsToday: 0,
          addedToday: 0,
          onReview: () {},
          onAddWord: () {},
        );
    await show(tester, card(hasWords: false));
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    expect(find.text('Ôn hết từ đến hạn'), findsNothing);
    expect(
      tester.getTopLeft(find.textContaining('Thêm một')).dy,
      lessThan(tester.getTopLeft(find.text('Ôn lại khi từ đến hạn')).dy),
    );
    await show(tester, card(hasWords: true));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Ôn hết từ đến hạn'), findsOneWidget);
  });

  test('màu chữ trên thẻ và trên nút đạt tương phản', () {
    for (final style in AppStyle.values) {
      final p = AppPalette.of(style);
      expect(_contrast(p.onAccent, p.accentStrong), greaterThanOrEqualTo(4.5), reason: '${style.name} nút');
      expect(_contrast(p.onAccent, p.accentDeep), greaterThanOrEqualTo(4.5), reason: '${style.name} nút');
      for (final under in p.background) {
        final card = Color.alphaBlend(p.card(0.08), under);
        expect(_contrast(p.ink, card), greaterThanOrEqualTo(4.5), reason: '${style.name} chữ');
        expect(_contrast(p.dangerText, card), greaterThanOrEqualTo(4.5), reason: '${style.name} báo lỗi');
        expect(_contrast(p.badgeText, card), greaterThanOrEqualTo(4.5), reason: '${style.name} nhãn đỏ');
        // Biểu tượng và chữ đậm màu nhấn
        expect(_contrast(p.accentInk, card), greaterThanOrEqualTo(4), reason: '${style.name} màu nhấn');
      }
    }
  });
}
