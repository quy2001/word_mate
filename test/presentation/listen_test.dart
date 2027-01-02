import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/widgets/listen_buttons.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Tốc độ đang đặt tại lúc máy đọc từng câu.
  late List<(String, double)> spoken;

  /// Lượt đọc đi qua cả đồng hồ thật lẫn đồng hồ giả của test.
  Future<void> settleSpeech(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
      await tester.pump();
    }
  }

  setUp(() {
    spoken = [];
    var rate = -1.0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async {
        if (call.method == 'setSpeechRate') rate = call.arguments as double;
        if (call.method == 'speak') {
          final text = call.arguments is Map ? (call.arguments as Map)['text'] : call.arguments;
          spoken.add((text as String, rate));
        }
        return 1;
      },
    );
  });

  test('nghe chậm chỉ áp dụng cho lượt đó, lượt sau lại về tốc độ thường', () async {
    await AudioHelper().play('window');
    await AudioHelper().play('window', isSlow: true);
    await AudioHelper().play('window');
    final rates = [for (final (_, rate) in spoken) rate];
    expect(rates, hasLength(3));
    expect(rates[1], lessThan(rates[0] * 0.7));
    expect(rates[2], rates[0]);
  });

  test('bấm chậm rồi bấm thường ngay thì chỉ đọc lượt sau, đúng tốc độ', () async {
    await AudioHelper().play('window');
    final normal = spoken.single.$2;
    spoken.clear();
    await Future.wait([AudioHelper().play('door', isSlow: true), AudioHelper().play('window')]);
    expect(spoken, [('window', normal)]);
  });

  for (final locale in const [Locale('vi'), Locale('en')]) {
    testWidgets('nút nghe chậm của từ và câu, máy nhỏ chữ to không tràn ($locale)', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const sentence = ExampleSentence(text: 'She opened the window.', start: 15, end: 21, translation: 'Cô ấy mở cửa sổ.');
      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          locale: locale,
          theme: ThemeData(extensions: [AppPalette.of(AppStyle.classic)]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(body: Column(children: [ListenButtons('window'), HighlightedSentence(sentence)])),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(locale);
      await tester.tap(find.byTooltip(l10n.listenSlowly));
      await settleSpeech(tester);
      await tester.tap(find.byTooltip(l10n.listenSentenceSlowly));
      await settleSpeech(tester);
      await tester.tap(find.byTooltip(l10n.listen));
      await settleSpeech(tester);
      expect([for (final (text, _) in spoken) text], ['window', 'She opened the window.', 'window']);
      expect(spoken[0].$2, spoken[1].$2);
      expect(spoken[0].$2, lessThan(spoken[2].$2));
      expect(tester.takeException(), isNull);
    });
  }
}
