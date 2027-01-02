import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';

void main() {
  Future<void> open(WidgetTester tester) => tester.pumpWidget(MaterialApp(
        theme: AppPalette.of(AppStyle.bay).themeData,
        home: const Scaffold(body: SceneView(style: AppStyle.bay, learned: 3, goal: 10)),
      ));

  /// Số hình được vẽ trong một giây trên màn hình 60 Hz.
  Future<int> framesInOneSecond(WidgetTester tester) async {
    var frames = 0;
    var isCounting = true;
    tester.binding.addPersistentFrameCallback((_) {
      if (isCounting) frames++;
    });
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(microseconds: 16667));
    }
    isCounting = false;
    return frames;
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await framesInOneSecond(tester);
    }
  }

  testWidgets('không chạm vài giây thì vẽ một nửa, chạm lại thì vẽ đủ', (tester) async {
    await open(tester);
    await wait(tester, 2);
    expect(await framesInOneSecond(tester), greaterThan(55));
    await wait(tester, 4);
    expect(await framesInOneSecond(tester), inInclusiveRange(25, 35));
    await tester.tapAt(const Offset(200, 200));
    expect(await framesInOneSecond(tester), greaterThan(55));
  });

  testWidgets('khung che lên thì cảnh dừng, đóng khung thì chạy tiếp', (tester) async {
    await open(tester);
    await wait(tester, 2);
    final context = tester.element(find.byType(SceneView));
    showModalBottomSheet<void>(context: context, builder: (_) => const SizedBox(height: 200));
    await wait(tester, 1);
    expect(await framesInOneSecond(tester), 0);
    Navigator.of(context).pop();
    await wait(tester, 1);
    expect(await framesInOneSecond(tester), greaterThan(55));
  });

  testWidgets('đang vẽ thưa mà khung che lên hay rời màn thì không còn hẹn giờ', (tester) async {
    await open(tester);
    await wait(tester, 7);
    final context = tester.element(find.byType(SceneView));
    showModalBottomSheet<void>(context: context, builder: (_) => const SizedBox(height: 200));
    await wait(tester, 1);
    expect(await framesInOneSecond(tester), 0);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
