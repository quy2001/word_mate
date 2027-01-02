import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/motion/style_reveal.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';

Future<Uint8List> _pixels(SceneArt art, double t) async {
  final recorder = ui.PictureRecorder();
  art.paintAll(Canvas(recorder), t, SceneArt.maxSlots, 5.5);
  final image = await recorder.endRecording().toImage(SceneArt.width.toInt(), SceneArt.height.toInt());
  final data = await image.toByteData();
  return data!.buffer.asUint8List();
}

/// Phần điểm ảnh khác nhau rõ rệt giữa hai hình.
double _difference(Uint8List a, Uint8List b) {
  var changed = 0;
  for (var i = 0; i < a.length; i += 4) {
    if ((a[i] - b[i]).abs() + (a[i + 1] - b[i + 1]).abs() + (a[i + 2] - b[i + 2]).abs() > 24) changed++;
  }
  return changed / (a.length / 4);
}

void main() {
  Widget app(Widget home, {bool still = false, AppStyle style = AppStyle.classic}) => MaterialApp(
        theme: AppPalette.of(style).themeData,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: StyleReveal(child: child!),
        ),
        home: Scaffold(body: home),
      );

  Finder painter(String name) => find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == name);

  group('cảnh', () {
    for (final style in AppStyle.scenes) {
      test('${style.name}: vòng lặp khớp đầu với cuối', () async {
        final art = SceneArt.of(style)!;
        final start = await _pixels(art, 0);
        expect(_difference(start, await _pixels(art, 1 - 1e-6)), lessThan(0.0005));
        // Giữa chừng thì phải khác, để chắc phép so sánh có tác dụng
        expect(_difference(start, await _pixels(art, 0.4)), greaterThan(0.01));
      });

      testWidgets('${style.name}: chạm vào không lỗi, hiệu ứng tự hết', (tester) async {
        await tester.pumpWidget(app(SceneView(style: style, learned: 3, goal: 10), style: style));
        await tester.pump(const Duration(seconds: 2));
        await tester.tapAt(const Offset(200, 200));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 250));
        }
        await tester.pumpWidget(app(SceneView(style: style, learned: 4, goal: 10), style: style));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('giảm chuyển động thì cảnh đứng yên và đã nở đủ', (tester) async {
      await tester.pumpWidget(app(const SceneView(style: AppStyle.terrace, learned: 5, goal: 10), still: true));
      await tester.pump();
      await tester.tapAt(const Offset(200, 200));
      // Còn bộ đếm giờ hay hiệu ứng nào chạy thì pumpAndSettle sẽ quá hạn
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('đổi giao diện', () {
    for (final still in [false, true]) {
      testWidgets(still ? 'giảm chuyển động thì đổi thẳng' : 'loang ra rồi dọn ảnh chụp', (tester) async {
        var changes = 0;
        await tester.pumpWidget(app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => StyleReveal.run(context, () => changes++),
              child: const Text('đổi'),
            ),
          ),
          still: still,
        ));
        await tester.tap(find.text('đổi'));
        expect(changes, 1);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(painter('_HolePainter'), still ? findsNothing : findsOneWidget);
        // Bấm lần nữa khi đang loang vẫn đổi ngay
        await tester.tap(find.text('đổi'));
        expect(changes, 2);
        await tester.pumpAndSettle();
        expect(painter('_HolePainter'), findsNothing);
      });
    }

    testWidgets('rời app giữa chừng thì bỏ ảnh chụp', (tester) async {
      await tester.pumpWidget(app(Builder(
        builder: (context) => TextButton(onPressed: () => StyleReveal.run(context, () {}), child: const Text('đổi')),
      )));
      await tester.tap(find.text('đổi'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(painter('_HolePainter'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(painter('_HolePainter'), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
  });

  testWidgets('pháo giấy tự biến mất, giảm chuyển động thì không có', (tester) async {
    Widget button() => Builder(
        builder: (context) => TextButton(onPressed: () => Celebration.show(context), child: const Text('hoan hô')));
    await tester.pumpWidget(app(button()));
    await tester.tap(find.text('hoan hô'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(painter('_RainPainter'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(painter('_RainPainter'), findsNothing);

    await tester.pumpWidget(app(button(), still: true));
    await tester.tap(find.text('hoan hô'));
    await tester.pump();
    expect(painter('_RainPainter'), findsNothing);
  });

  testWidgets('số chạy tới đúng giá trị, trình đọc màn hình chỉ nghe số cuối', (tester) async {
    const style = TextStyle(fontSize: 20);
    await tester.pumpWidget(app(CountText.whole(8, suffix: '/10', style: style)));
    expect(find.bySemanticsLabel('8/10'), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('8/10'), findsOneWidget);

    await tester.pumpWidget(app(CountText.whole(9, suffix: '/10', style: style), still: true));
    await tester.pump();
    expect(find.text('9/10'), findsOneWidget);
  });
}
