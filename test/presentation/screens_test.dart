import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/domain/usecases/add_card_usecase.dart';
import 'package:word_mate/core/utils/home_widget_channel.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/home_widget/home_widget_sync.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/presentation/views/add_word/add_word_bottom_sheet.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_bloc.dart';
import 'package:word_mate/domain/usecases/update_card_usecase.dart';
import 'package:word_mate/presentation/views/edit_word/edit_word_bottom_sheet.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_bloc.dart';
import 'package:word_mate/data/data_sources/local/app_settings_dao.dart';
import 'package:word_mate/data/repositories/app_settings_repository_impl.dart';
import 'package:word_mate/data/repositories/home_repository_impl.dart';
import 'package:word_mate/domain/usecases/get_home_data_usecase.dart';
import 'package:word_mate/domain/usecases/get_topics_usecase.dart';
import 'package:word_mate/presentation/views/flash_card/bloc/flash_card_bloc.dart';
import 'package:word_mate/presentation/views/flash_card/flash_card_screen.dart';
import 'package:word_mate/presentation/views/flash_card/widgets/flash_card_face.dart';
import 'package:word_mate/presentation/views/flash_card/widgets/flash_card_widget.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';
import 'package:word_mate/presentation/views/word_detail/word_detail_screen.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_event.dart';
import 'package:word_mate/presentation/views/home/home_screen.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_bloc.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_bloc.dart';
import 'package:word_mate/presentation/widgets/topics/add_topic_card.dart';
import 'package:word_mate/presentation/views/topics/bloc/topic_words_bloc.dart';
import 'package:word_mate/presentation/views/topics/topic_words_screen.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_bloc.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_state.dart';
import 'package:word_mate/presentation/views/register/bloc/register_bloc.dart';
import 'package:word_mate/domain/usecases/save_user_profile_usecase.dart';
import 'package:word_mate/domain/usecases/get_stats_usecase.dart';
import 'package:word_mate/presentation/views/stats/bloc/stats_bloc.dart';
import 'package:word_mate/core/utils/csv_file_service.dart';
import 'package:word_mate/data/data_sources/local/backup_dao.dart';
import 'package:word_mate/data/repositories/backup_repository_impl.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/domain/repositories/backup_repository.dart';
import 'package:word_mate/domain/services/study_reminder.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_bloc.dart';

import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';
import 'package:word_mate/presentation/views/appearance/appearance_screen.dart';

import 'package:word_mate/domain/repositories/sentence_repository.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/presentation/views/startup_error_app.dart';
import 'package:word_mate/presentation/views/practice/practice_cubit.dart';
import 'package:word_mate/presentation/views/practice/practice_screen.dart';
import 'package:word_mate/presentation/views/practice/widgets/choice_tile.dart';
import 'package:word_mate/presentation/views/practice/widgets/exercise_view.dart';
import 'package:word_mate/presentation/views/use_word/use_word_cubit.dart';
import 'package:word_mate/presentation/views/use_word/use_word_screen.dart';

import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/data/repositories/word_pack_repository_impl.dart';
import 'package:word_mate/presentation/keyboard.dart';
import 'package:word_mate/presentation/widgets/add_word/topic_picker.dart';
import 'package:word_mate/presentation/widgets/add_word/word_sheet.dart';
import 'package:word_mate/presentation/views/register/register_screen.dart';
import 'package:word_mate/presentation/widgets/topics/topic_card.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/custom_bottom_nav.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_cubit.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_screen.dart';
import 'package:word_mate/presentation/widgets/word_packs/word_pack_tile.dart';

import '../helpers/test_database.dart';

/// Font mặc định của môi trường test rộng gấp đôi font thật, gây tràn layout giả.
Future<void> _loadFont() async {
  final loader = FontLoader('Inter');
  for (final style in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Inter-$style.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {

  TestWidgetsFlutterBinding.ensureInitialized();

  // Kho câu dùng chung giữa các test: nạp sẵn ngoài đồng hồ giả, nếu không các
  // test sau sẽ chờ mãi kết quả gắn với đồng hồ của test đã xong.
  setUpAll(() => FakeDictionary().examples('window'));

  setUpAll(_loadFont);

  late TestDatabase db;
  late FakeHomeWidgets phoneWidgets;
  late FakeNotifications notifications;
  late FakeFiles files;
  late FakeDictionary dictionary;
  useTestDatabase((d) {
    db = d;
    notifications = FakeNotifications();
    files = FakeFiles();
    dictionary = FakeDictionary();
    final settings = AppSettingsRepositoryImpl(AppSettingsDao(db.app));
    injector
      ..registerSingleton<AppSettingsRepository>(settings)
      ..registerSingleton(AppearanceCubit(settings))
      ..registerSingleton<HomeWidgetChannel>(phoneWidgets = FakeHomeWidgets())
      ..registerSingleton(HomeWidgetSync(
          settings, HomeRepositoryImpl(db.homeDao), injector(), phoneWidgets))
      ..registerSingleton<BackupRepository>(BackupRepositoryImpl(BackupDao(db.app)))
      ..registerSingleton<CsvFileService>(files)
      ..registerSingleton(StudyReminder(settings, HomeRepositoryImpl(db.homeDao), notifications))
      ..registerFactory(() => TopicWordsBloc(db.cards))
      ..registerFactory(() => WordDetailBloc(db.cards, dictionary))
      ..registerFactory(() => FlashCardBloc(db.cards))
      ..registerSingleton<SentenceRepository>(db.sentences)
      ..registerFactory(() => PracticeCubit(db.cards, dictionary))
      ..registerFactory(() => WordPacksCubit(WordPackRepositoryImpl(db.cards, dictionary)))
      ..registerFactory(() => UseWordCubit(db.sentences, dictionary))
      ..registerFactory(() => TopicsBloc(GetTopicsUseCase(db.cards), db.cards))
      ..registerFactory(() => StatsBloc(GetStatsUseCase(HomeRepositoryImpl(db.homeDao))))
      ..registerFactory(() => BottomNavBloc())
      ..registerFactory(() => HomeBloc(GetHomeDataUseCase(
          HomeRepositoryImpl(db.homeDao), AppSettingsRepositoryImpl(AppSettingsDao(db.app)))))
      ..registerSingleton<DictionaryRepository>(dictionary)
      ..registerFactory(() => EditWordBloc(UpdateCardUseCase(db.cards), db.cards, dictionary))
      ..registerFactory(() => AddWordBloc(
          AddCardUseCase(db.cards), db.cards, dictionary));
  });
  tearDown(() => injector.reset());

  Future<void> pumpDb(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  /// Cuộn trang tới khi thấy trọn dòng chữ [text].
  Future<void> reveal(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(find.text(text), 100, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text(text));
    await pumpDb(tester);
  }

  Future<void> show(WidgetTester tester, Widget home, {String language = 'vi'}) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final router = GoRouter(observers: [KeyboardRouteObserver()], routes: [GoRoute(path: '/', builder: (_, __) => home)]);
    await tester.pumpWidget(BlocProvider.value(
      value: injector<AppearanceCubit>(),
      child: ScreenFit(
        child: BlocBuilder<AppearanceCubit, AppearanceState>(
          buildWhen: (a, b) => a.style != b.style,
          builder: (_, state) => MaterialApp.router(
            theme: AppPalette.of(state.style).themeData,
            themeAnimationStyle: AnimationStyle.noAnimation,
            scrollBehavior: const AppScrollBehavior(),
            builder: (_, child) => KeyboardDismisser(child: child!),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    ));
    await pumpDb(tester);
  }

  testWidgets('xoá từ ở màn chi tiết thì danh sách được làm mới', (tester) async {
    await tester.runAsync(() async {
      await db.cards.addCard(word: 'cat', meaning: 'mèo', topicId: 1);
      await db.cards.addCard(word: 'dog', meaning: 'chó', topicId: 1);
    });
    await show(tester, const TopicWordsScreen(initialTopicId: 1, initialTopicName: 'Giao tiếp'));

    await tester.tap(find.text('cat'));
    await pumpDb(tester);
    expect(find.text('0%'), findsOneWidget); // từ mới chưa ghi nhớ
    await tester.ensureVisible(find.text('Xoá'));
    await pumpDb(tester);
    await tester.tap(find.text('Xoá'));
    await pumpDb(tester);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Xoá')));
    await pumpDb(tester);

    expect(find.text('dog'), findsOneWidget);
    expect(find.text('cat'), findsNothing);
  });

  testWidgets('thêm từ trùng thì báo lỗi ngay trong sheet', (tester) async {
    await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo'));
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showAddWordBottomSheet(context),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await pumpDb(tester);
    await tester.enterText(find.byType(TextField).first, 'cat');
    await tester.enterText(find.byType(TextField).last, 'mèo');
    await pumpDb(tester);
    await tester.tap(find.text('Thêm từ ✨'));
    await pumpDb(tester);

    expect(find.text('Từ này đã có trong danh sách của bạn.'), findsOneWidget);
    expect(await tester.runAsync(() => db.cardDao.getCards()), hasLength(1));
  });

  group('bảng thêm và sửa từ', () {
    Future<void> openSheet(WidgetTester tester, Future<void> Function(BuildContext context) open) async {
      await show(
        tester,
        Scaffold(
          body: Builder(builder: (context) => TextButton(onPressed: () => open(context), child: const Text('open'))),
        ),
      );
      await tester.tap(find.text('open'));
      await pumpDb(tester);
    }

    testWidgets('mở bàn phím vẫn thấy nút lưu, thiếu ô nào thì nhắc và đưa tới ô đó', (tester) async {
      await openSheet(tester, showAddWordBottomSheet);
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await pumpDb(tester);
      final button = find.text('Thêm từ ✨');
      expect(tester.getBottomLeft(button).dy, lessThan(844 - 336));
      bool isFocused(int i) =>
          tester.widget<TextField>(find.byType(TextField).at(i)).focusNode!.hasFocus;

      await tester.tap(button);
      await pumpDb(tester);
      expect(find.text('Bạn nhập từ tiếng Anh trước nhé.'), findsOneWidget);
      expect(isFocused(0), isTrue);

      await tester.enterText(find.byType(TextField).first, 'cat');
      await pumpDb(tester);
      await tester.tap(button);
      await pumpDb(tester);
      expect(find.text('Bạn nhập thêm nghĩa nữa nhé.'), findsOneWidget);
      expect(isFocused(1), isTrue);
      expect(await tester.runAsync(() => db.cardDao.getCards()), isEmpty);

      await tester.enterText(find.byType(TextField).last, 'mèo');
      await pumpDb(tester);
      expect(find.text('Bạn nhập thêm nghĩa nữa nhé.'), findsNothing);
      await tester.tap(button);
      await pumpDb(tester);
      expect(await tester.runAsync(() => db.cardDao.getCards()), hasLength(1));
    });

    testWidgets('gợi ý nghĩa tiếng Việt: chạm để điền, ghép, bỏ', (tester) async {
      await openSheet(tester, showAddWordBottomSheet);
      String meaning() => tester.widget<TextField>(find.byType(TextField).last).controller!.text;
      await tester.enterText(find.byType(TextField).first, 'fast');
      await pumpDb(tester);
      expect(find.text('sự ăn chay'), findsOneWidget);

      await tester.tap(find.text('nhanh, mau'));
      await pumpDb(tester);
      expect(meaning(), 'nhanh, mau');
      expect(find.text('sự ăn chay'), findsNothing); // đã chọn tính từ
      await tester.tap(find.text('chắc chắn'));
      await pumpDb(tester);
      expect(meaning(), 'nhanh, mau; chắc chắn');
      await tester.tap(find.text('nhanh, mau'));
      await pumpDb(tester);
      expect(meaning(), 'chắc chắn');

      await tester.tap(find.text('Lưu và thêm từ khác'));
      await pumpDb(tester);
      expect(find.text('chắc chắn'), findsNothing);
      final card = (await tester.runAsync(() => db.cardDao.getCards()))!.single;
      expect((card['meaning'], card['type']), ('chắc chắn', 'adj'));
    });

    testWidgets('chạm nghĩa trong từ điển thì chọn loại từ, tạo chủ đề mới thì chọn luôn', (tester) async {
      await openSheet(tester, showAddWordBottomSheet);
      await tester.enterText(find.byType(TextField).first, 'fast');
      await tester.enterText(find.byType(TextField).last, 'nhanh');
      await pumpDb(tester);
      expect(find.text('/fast/'), findsOneWidget);

      final sense = find.textContaining('fast adj definition', findRichText: true);
      await tester.ensureVisible(sense);
      await tester.pump();
      await tester.tap(sense);
      await tester.ensureVisible(find.text('Chọn chủ đề'));
      await tester.pump();
      await tester.tap(find.text('Chọn chủ đề'));
      await pumpDb(tester);
      await tester.tap(find.text('Chủ đề mới'));
      await pumpDb(tester);
      await tester.enterText(find.byType(TextField).last, 'Thể thao');
      await tester.tap(find.text('Thêm'));
      await pumpDb(tester);
      await tester.tap(find.text('Thêm từ ✨'));
      await pumpDb(tester);
      final card = (await tester.runAsync(() => db.cardDao.getCards()))!.single;
      expect(card['type'], 'adj');
      expect(card['topic_id'], await tester.runAsync(() => db.cards.findTopicId('Thể thao')));
    });

    testWidgets('chủ đề: nhiều hay ít bảng vẫn cao như nhau, tìm không dấu rồi chọn', (tester) async {
      await openSheet(tester, showAddWordBottomSheet);
      final few = tester.getSize(find.byType(WordSheet));
      await tester.tapAt(const Offset(195, 5));
      await pumpDb(tester);
      await tester.runAsync(() async {
        for (var i = 0; i < 40; i++) {
          await db.cards.addTopic(name: 'Chủ đề số $i');
        }
        await db.cards.addTopic(name: 'Ẩm thực');
      });
      await openSheet(tester, showAddWordBottomSheet);
      expect(tester.getSize(find.byType(WordSheet)), few);

      await tester.enterText(find.byType(TextField).first, 'fast');
      await tester.enterText(find.byType(TextField).last, 'nhanh');
      await pumpDb(tester);
      await tester.ensureVisible(find.text('Chọn chủ đề'));
      await tester.pump();
      await tester.tap(find.text('Chọn chủ đề'));
      await pumpDb(tester);
      final list = tester.getSize(find.byType(BottomSheet).last);
      await tester.enterText(find.byType(TextField).last, 'am thuc');
      await pumpDb(tester);
      expect(tester.getSize(find.byType(BottomSheet).last), list);
      expect(find.text('Chủ đề số 1'), findsNothing);
      await tester.tap(find.text('Ẩm thực'));
      await pumpDb(tester);
      expect(find.text('Ẩm thực'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(find.text('Thêm từ ✨'));
      await pumpDb(tester);
      final card = (await tester.runAsync(() => db.cardDao.getCards()))!.single;
      expect(card['topic_id'], await tester.runAsync(() => db.cards.findTopicId('Ẩm thực')));
    });

    testWidgets('chủ đề: ô chọn cao như nhau khi chưa đọc xong, khi có và khi chọn rồi', (tester) async {
      final heights = <double>{};
      for (final (count, selected) in const [(0, null), (0, 3), (6, null), (6, 3), (100, 3)]) {
        await show(
          tester,
          Scaffold(
            body: Column(children: [
              TopicPicker(
                topics: [for (var i = 1; i <= count; i++) {'topic_id': i, 'name': 'Tên chủ đề rất là dài số $i ' * 3}],
                selected: selected,
                onSelected: (_) {},
              ),
            ]),
          ),
        );
        heights.add(tester.getSize(find.byType(TopicPicker)).height);
      }
      expect(heights, hasLength(1));
    });

    for (final style in [AppStyle.classic, AppStyle.terrace]) {
      testWidgets('${style.name}: chữ to, đổi cỡ màn hình, có bàn phím, không tràn', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final id = (await tester.runAsync(() async {
          await injector<AppearanceCubit>().selectStyle(style);
          return db.cards.addCard(word: 'internationalization', meaning: 'sự quốc tế hoá phần mềm', type: 'noun');
        }))!;
        final card = (await tester.runAsync(() => db.card(id)))!;
        for (final (open, name) in [
          (showAddWordBottomSheet, 'thêm'),
          ((BuildContext context) => showEditWordBottomSheet(context, cardData: card), 'sửa'),
        ]) {
          await openSheet(tester, open);
          await tester.enterText(find.byType(TextField).first, 'internationalization');
          await pumpDb(tester);
          if (name == 'thêm') await tester.tap(find.text('Thêm từ ✨'));
          for (final (size, keyboard) in const [
            (Size(390, 844), 336.0), (Size(320, 568), 253.0), (Size(320, 568), 0.0), (Size(390, 380), 250.0), //
            (Size(820, 1180), 320.0), (Size(1180, 820), 420.0), (Size(320, 1180), 320.0), (Size(844, 390), 0.0),
          ]) {
            tester.view
              ..physicalSize = size
              ..viewInsets = FakeViewPadding(bottom: keyboard);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 600));
            expect(tester.takeException(), isNull, reason: '$name $size $keyboard');
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  });

  testWidgets('đổi ngôn ngữ từ nút thả xuống ở tiêu đề Cài đặt', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await show(tester, BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen()));
    tester.view.physicalSize = const Size(320, 568);
    await tester.tap(find.text('Cài đặt').last);
    await pumpDb(tester);
    expect(tester.takeException(), isNull);
    // Lúc đóng chỉ có lá cờ, mở ra mới thấy tên
    expect(find.text('Tiếng Anh'), findsNothing);
    expect(find.text('Tiếng Việt'), findsNothing);

    await tester.tap(find.byTooltip('Ngôn ngữ'));
    await pumpDb(tester);
    expect(find.text('Tiếng Việt'), findsOneWidget);
    await tester.tap(find.text('Tiếng Anh'));
    await pumpDb(tester);

    expect(find.text('Tiếng Anh'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Tiếng Anh')), findsOneWidget);
    expect(await tester.runAsync(() => injector<AppSettingsRepository>().getLocale()), 'en');
    expect(tester.takeException(), isNull);
  });

  for (final style in [AppStyle.classic, AppStyle.bay]) {
    testWidgets('${style.name}: chữ máy to gấp đôi, cả 4 mục đều không tràn', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(() async {
        await injector<AppearanceCubit>().selectStyle(style);
        await db.cards.addCard(word: 'internationalization', meaning: 'sự quốc tế hoá', type: 'noun', topicId: 1);
      });
      await show(tester, BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen()));
      expect(tester.takeException(), isNull, reason: 'Trang chủ');
      for (final tab in ['Chủ đề', 'Thống kê', 'Cài đặt']) {
        await tester.tap(find.text(tab).last);
        await pumpDb(tester);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  }

  testWidgets('màn đăng ký: đổi ngôn ngữ bằng lá cờ, biệt danh đang gõ còn nguyên', (tester) async {
    injector.registerFactory(() => RegisterBloc(SaveUserProfileUseCase(injector())));
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BlocProvider(
      create: (_) => LocaleBloc(injector()),
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (_, state) => ScreenFit(
          child: MaterialApp(
            theme: AppPalette.of(AppStyle.classic).themeData,
            locale: state.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RegisterScreen(),
          ),
        ),
      ),
    ));
    await pumpDb(tester);
    // Ảnh đã chọn sẵn, chỉ còn thiếu tên và có lời nhắc
    expect(find.textContaining('Nhập tên của bạn'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'An');
    await tester.pump();
    expect(find.textContaining('Nhập tên của bạn'), findsNothing);
    await tester.ensureVisible(find.byTooltip('Ngôn ngữ'));
    await pumpDb(tester);
    await tester.tap(find.byTooltip('Ngôn ngữ'));
    await pumpDb(tester);
    await tester.tap(find.text('Tiếng Anh'));
    await pumpDb(tester);

    expect(find.text('Choose your avatar'), findsOneWidget);
    expect(find.text('An'), findsOneWidget);
    expect(await tester.runAsync(() => injector<AppSettingsRepository>().getLocale()), 'en');
    expect(tester.takeException(), isNull);
  });

  group('cỡ màn hình', () {
    test('điện thoại giữ nguyên tỉ lệ thiết kế, tablet chỉ to hơn tối đa 1,25 lần', () {
      for (final size in const [Size(320, 568), Size(360, 640), Size(360, 800), Size(390, 844), Size(440, 956)]) {
        final (w, h) = ScreenFit.scaleOf(size);
        expect(w, closeTo(size.width / 375, 1e-9), reason: '$size');
        expect(h, closeTo(size.height / 812, 1e-9), reason: '$size');
      }
      for (final size in const [Size(600, 960), Size(744, 1133), Size(1180, 820), Size(1366, 1024), Size(844, 390)]) {
        final (w, h) = ScreenFit.scaleOf(size);
        expect(w, h);
        expect(w, inInclusiveRange(1, 1.25), reason: '$size');
      }
      expect(ScreenFit.scaleOf(Size.zero), (1, 1));
    });

    for (final (display, expected) in const [(Size(390, 844), 1), (Size(820, 1180), 4)]) {
      testWidgets('máy $display cho xoay $expected hướng', (tester) async {
        final calls = <MethodCall>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') calls.add(call);
          return null;
        });
        addTearDown(() =>
            tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
        tester.view.display
          ..devicePixelRatio = 1
          ..size = display;
        addTearDown(tester.view.display.reset);
        await tester.pumpWidget(const ScreenFit(child: SizedBox()));
        expect(calls.single.arguments, hasLength(expected));
      });
    }

    for (final style in [AppStyle.classic, AppStyle.riverNight]) {
      testWidgets('${style.name}: xoay và chia màn hình khi đang mở, chữ to, không tràn', (tester) async {
        late int id;
        await tester.runAsync(() async {
          for (var i = 0; i < 9; i++) {
            id = await db.cards.addCard(word: i == 0 ? 'internationalization' : 'word$i', meaning: 'nghĩa', topicId: 1);
          }
          final cubit = injector<AppearanceCubit>();
          await cubit.selectStyle(style);
          for (final type in {...cubit.state.layout.hidden}) {
            await cubit.toggleWidget(type);
          }
        });
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        Future<void> resizeAll(String where) async {
          for (final size in const [
            Size(820, 1180), Size(1180, 820), Size(320, 1180), Size(744, 1133), Size(600, 960), //
            Size(1366, 1024), Size(844, 390), Size(500, 520), Size(390, 844),
          ]) {
            tester.view.physicalSize = size;
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 600));
            expect(tester.takeException(), isNull, reason: '$where $size');
          }
        }

        final home = BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen());
        await show(tester, home);
        for (final tab in ['Trang chủ', 'Chủ đề', 'Thống kê', 'Cài đặt']) {
          await tester.tap(find.text(tab).last);
          await pumpDb(tester);
          await resizeAll(tab);
        }
        for (final (screen, name) in [
          (const AppearanceScreen(), 'Giao diện'),
          (const TopicWordsScreen(), 'Danh sách từ'),
          (const FlashCardScreen(isReviewMode: true), 'Học thẻ'),
          (const PracticeScreen(), 'Bài tập'),
          (const UseWordScreen(), 'Đặt câu'),
          (WordDetailScreen(cardId: id), 'Chi tiết từ'),
        ]) {
          await show(tester, screen);
          await resizeAll(name);
        }
      });
    }

    testWidgets('xoay ngang thì chia thêm cột, xoay lại thì về như cũ', (tester) async {
      await tester.runAsync(() async {
        for (final w in ['a1', 'b1', 'c1']) {
          await db.cards.addCard(word: w, meaning: 'm');
        }
      });
      await show(tester, const TopicWordsScreen());
      double y(String word) => tester.getTopLeft(find.text(word)).dy;
      expect(y('a1'), isNot(y('b1')));
      final fontSize = tester.getSize(find.text('a1')).height;

      tester.view.physicalSize = const Size(1180, 820);
      await pumpDb(tester);
      expect({y('a1'), y('b1'), y('c1')}, hasLength(1));

      tester.view.physicalSize = const Size(390, 844);
      await pumpDb(tester);
      expect(y('a1'), isNot(y('b1')));
      expect(tester.getSize(find.text('a1')).height, fontSize);
    });
  });

  group('tiếng Anh: không sót chữ tiếng Việt, máy nhỏ không tràn', () {
    final vietnamese = RegExp('[à-ãè-êìíò-õùúýăđĩũơưạ-ỹ]', caseSensitive: false);
    final seen = <String>{};

    void check(WidgetTester tester, String where) {
      expect(tester.takeException(), isNull, reason: where);
      final texts = [
        for (final w in tester.widgetList<RichText>(find.byType(RichText, skipOffstage: false))) w.text.toPlainText(),
        for (final w in tester.widgetList<Tooltip>(find.byType(Tooltip, skipOffstage: false))) w.message ?? '',
        for (final w in tester.widgetList<Semantics>(find.byType(Semantics, skipOffstage: false)))
          w.properties.label ?? '',
        for (final w in tester.widgetList<TextField>(find.byType(TextField, skipOffstage: false)))
          w.decoration?.hintText ?? '',
      ];
      seen.addAll(texts);
      expect(texts.where(vietnamese.hasMatch), isEmpty, reason: where);
      expect(texts.where(RegExp(r'\b1 (?:\w+ ){0,2}(?:words|reviews|days|seconds|minutes)\b').hasMatch), isEmpty, reason: where);
    }

    /// Cuộn không đọc cơ sở dữ liệu nên không cần chờ như pumpDb.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> open(WidgetTester tester, Widget home, String where) async {
      await show(tester, home, language: 'en');
      tester.view.physicalSize = const Size(320, 568);
      await pumpDb(tester);
      check(tester, where);
      final scroll = find.byType(Scrollable);
      if (scroll.evaluate().isEmpty) return;
      for (var i = 0; i < 4; i++) {
        await tester.drag(scroll.first, const Offset(0, -450), warnIfMissed: false);
        await settle(tester);
        check(tester, '$where, cuộn $i');
      }
    }

    for (final style in [AppStyle.classic, AppStyle.terrace]) {
      for (final words in [0, 1, 6]) {
        testWidgets('${style.name}, $words từ', (tester) async {
          int? id;
          await tester.runAsync(() async {
            await injector<AppearanceCubit>().selectStyle(style);
            for (var i = 0; i < words; i++) {
              id = await db.cards.addCard(word: 'word$i', meaning: 'meaning', type: 'noun', topicId: i.isEven ? 1 : null);
            }
            if (words > 1) await db.cards.reviewCard(cardId: id!, rating: 5);
          });
          for (final tab in ['Home', 'Topics', 'Stats', 'Settings']) {
            await show(tester, BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen()), language: 'en');
            await tester.tap(find.text(tab).last);
            await pumpDb(tester);
            check(tester, tab);
            final list = find.byType(Scrollable).first;
            for (var i = 0; i < 4; i++) {
              await tester.drag(list, const Offset(0, -500), warnIfMissed: false);
              await settle(tester);
              check(tester, '$tab, cuộn $i');
            }
          }
          await open(tester, const AppearanceScreen(), 'Giao diện');
          await open(tester, const TopicWordsScreen(), 'Danh sách từ');
          await open(tester, const FlashCardScreen(isReviewMode: true), 'Học thẻ');
          await open(tester, const PracticeScreen(), 'Bài tập');
          await open(tester, const UseWordScreen(), 'Đặt câu');
          if (id != null) await open(tester, WordDetailScreen(cardId: id!), 'Chi tiết từ');
          await show(
            tester,
            Builder(
              builder: (context) =>
                  TextButton(onPressed: () => showAddWordBottomSheet(context), child: const Text('open')),
            ),
            language: 'en',
          );
          await tester.tap(find.text('open'));
          await pumpDb(tester);
          check(tester, 'Thêm từ');
          expect(seen.length, greaterThan(40)); // chắc chắn có đọc được chữ
        });
      }
    }
  });

  testWidgets('chỉ chúc mừng đúng lúc vừa chạm mục tiêu ngày', (tester) async {
    final rain = find.byWidgetPredicate((w) => w is CustomPaint && '${w.painter.runtimeType}' == '_RainPainter');
    final ids = <int>[];
    await tester.runAsync(() async {
      await injector<AppSettingsRepository>().saveDailyGoal(2);
      for (final w in ['a1', 'b1', 'c1']) {
        ids.add(await db.cards.addCard(word: w, meaning: 'm'));
      }
      await db.cards.reviewCard(cardId: ids[0], rating: 5);
    });
    await show(tester, const HomeScreen());
    final bloc = tester.element(find.text('Chủ đề').last).read<HomeBloc>();
    Future<void> learn(int id) async {
      await tester.runAsync(() => db.cards.reviewCard(cardId: id, rating: 5));
      bloc.add(LoadHomeDataEvent());
      await pumpDb(tester);
    }

    expect(rain, findsNothing);
    await learn(ids[1]);
    expect(rain, findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(rain, findsNothing);
    await learn(ids[2]); // vượt mục tiêu thì thôi
    expect(rain, findsNothing);
  });

  group('flashcard', () {
    testWidgets('trả lời bằng nút, xem tổng kết, học lại từ chưa nhớ', (tester) async {
      await tester.runAsync(() async {
        await db.cards.addCard(word: 'cat', meaning: 'mèo');
        await db.cards.addCard(word: 'dog', meaning: 'chó');
      });
      await show(tester, const FlashCardScreen(isReviewMode: true));
      expect(find.text('1/2'), findsOneWidget);

      await tester.tap(find.text('Chưa nhớ'));
      await pumpDb(tester);
      expect(find.text('2/2'), findsOneWidget);
      await tester.tap(find.text('Đã nhớ'));
      await pumpDb(tester);

      expect(find.text('Bạn nhớ 1/2 từ'), findsOneWidget);
      await tester.tap(find.text('Học lại 1 từ chưa nhớ'));
      await pumpDb(tester);
      expect(find.text('1/1'), findsOneWidget);
      expect(find.text('cat'), findsOneWidget);
      expect(await tester.runAsync(db.reviewCount), 2);
    });

    testWidgets('bấm nút hai lần liên tiếp chỉ tính một thẻ', (tester) async {
      await tester.runAsync(() async {
        for (final w in ['a1', 'b1', 'c1']) {
          await db.cards.addCard(word: w, meaning: 'm');
        }
      });
      await show(tester, const FlashCardScreen());
      await tester.tap(find.text('Đã nhớ'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Đã nhớ'));
      await pumpDb(tester);
      expect(find.text('2/3'), findsOneWidget);
      expect(await tester.runAsync(db.reviewCount), 1);
    });

    testWidgets('vuốt thẻ và hoàn tác vẫn hoạt động', (tester) async {
      await tester.runAsync(() async {
        await db.cards.addCard(word: 'cat', meaning: 'mèo');
        await db.cards.addCard(word: 'dog', meaning: 'chó');
      });
      await show(tester, const FlashCardScreen(isReviewMode: true));
      await tester.drag(find.text('cat'), const Offset(200, 0));
      await pumpDb(tester);
      expect(find.text('Đã nhớ · 1'), findsOneWidget);
      await tester.tap(find.byTooltip('Hoàn tác'));
      await pumpDb(tester);
      expect(find.text('1/2'), findsOneWidget);
      expect(await tester.runAsync(db.reviewCount), 0);
    });

    testWidgets('mặt sau có từ gốc, nghĩa; ví dụ dài không tràn', (tester) async {
      await tester.runAsync(() async {
        final id = await db.cards.addCard(
            word: 'cat', meaning: 'mèo', example: 'A very long example sentence. ' * 40);
        expect(id, isPositive);
      });
      await show(tester, const FlashCardScreen());
      await tester.tap(find.text('cat'));
      await pumpDb(tester);
      expect(find.text('mèo'), findsOneWidget);
      expect(find.text('cat'), findsOneWidget);
    });

    testWidgets('gợi ý: hiện câu tiếng Anh, chưa lộ nghĩa, không lật thẻ; mặt sau có bản dịch', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'window', meaning: 'cửa sổ', type: 'noun'));
      await show(tester, const FlashCardScreen());
      expect(find.text('Danh từ'), findsOneWidget);
      expect(find.byTooltip('Chưa nhớ đúng lần nào gần đây'), findsOneWidget);
      expect(find.byType(HighlightedSentence), findsNothing);

      await tester.tap(find.text('Gợi ý'));
      await pumpDb(tester);
      final hint = tester.widget<HighlightedSentence>(find.byType(HighlightedSentence));
      expect(hint.sentence.usedForm.toLowerCase(), startsWith('window'));
      expect(hint.sentence.translation, isNotEmpty);
      expect(find.text(hint.sentence.translation), findsNothing);
      expect(find.text('cửa sổ'), findsNothing);

      await tester.tap(find.text('window'));
      await pumpDb(tester);
      expect(find.text('cửa sổ'), findsOneWidget);
      expect(find.text(hint.sentence.translation), findsOneWidget);
    });

    testWidgets('kéo thẻ thì hiện dấu theo hướng kéo, thả ra thì mất', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo'));
      await show(tester, const FlashCardScreen());
      final drag = await tester.startGesture(tester.getCenter(find.text('cat')));
      await drag.moveBy(const Offset(-30, 0));
      await drag.moveBy(const Offset(-50, 0));
      await tester.pump();
      expect(find.text('Chưa nhớ'), findsNWidgets(2));
      expect(find.text('Đã nhớ'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await drag.up();
      await pumpDb(tester);
      expect(find.text('Chưa nhớ'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
    });

    testWidgets('máy bật giảm chuyển động: thẻ đứng yên hẳn, vẫn lật và trả lời được', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo'));
      await show(tester, const FlashCardScreen());
      expect(tester.hasRunningAnimations, isFalse);
      await tester.tap(find.text('cat'));
      await pumpDb(tester);
      expect(find.text('mèo'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.tap(find.text('Đã nhớ'));
      await pumpDb(tester);
      expect(find.text('Bạn nhớ 1/1 từ'), findsOneWidget);
    });

    testWidgets('tranh trên thẻ theo giao diện, nhớ thêm từ thì nở thêm, hoàn tác thì bớt', (tester) async {
      await tester.runAsync(() async {
        await injector<AppearanceCubit>().selectStyle(AppStyle.bay);
        for (final w in ['a1', 'b1', 'c1']) {
          await db.cards.addCard(word: w, meaning: 'm');
        }
      });
      await show(tester, const FlashCardScreen());
      SceneView scene() => tester.widget(find.byType(SceneView));
      expect(scene().style, AppStyle.bay);
      expect((scene().learned, scene().goal), (0, 3));
      await tester.tap(find.text('Đã nhớ'));
      await pumpDb(tester);
      expect((scene().initialLearned, scene().learned), (0, 1));
      await tester.tap(find.text('Chưa nhớ'));
      await pumpDb(tester);
      expect((scene().initialLearned, scene().learned), (1, 1));
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Hoàn tác'));
        await pumpDb(tester);
      }
      expect(scene().learned, 0);
    });

    testWidgets('từ không có câu mẫu thì không mời gợi ý', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'zzqx', meaning: 'nghĩa'));
      await show(tester, const FlashCardScreen());
      expect(find.text('Gợi ý').hitTestable(), findsNothing);
    });

    testWidgets('thấy mép tối đa hai thẻ phía sau, hết dần khi gần xong', (tester) async {
      await tester.runAsync(() async {
        for (final w in ['a1', 'b1', 'c1']) {
          await db.cards.addCard(word: w, meaning: 'm', type: 'verb');
        }
      });
      await show(tester, const FlashCardScreen());
      for (final beneath in [2, 1, 0]) {
        expect(find.byType(FlashCardBack), findsNWidgets(beneath));
        await tester.tap(find.text('Đã nhớ').hitTestable().evaluate().isEmpty ? find.textContaining('Đã nhớ') : find.text('Đã nhớ'));
        await pumpDb(tester);
      }
    });

    for (final style in AppStyle.values) {
      testWidgets('${style.name}: máy nhỏ, chữ to gấp đôi, xoay ngang, hai mặt không tràn', (tester) async {
        await tester.runAsync(() async {
          await injector<AppearanceCubit>().selectStyle(style);
          await db.cards.addCard(word: 'misunderstanding', meaning: 'sự hiểu lầm giữa hai bên', type: 'noun', ipa: '/ˌmɪsʌndərˈstændɪŋ/', example: 'It was a misunderstanding.');
        });
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await show(tester, const FlashCardScreen());
        for (final size in const [Size(320, 568), Size(740, 360), Size(1024, 1366)]) {
          tester.view.physicalSize = size;
          await pumpDb(tester);
          expect(tester.takeException(), isNull, reason: 'mặt trước $size');
          await tester.tapAt(tester.getTopLeft(find.byType(FlashCardWidget)) + const Offset(8, 60));
          await pumpDb(tester);
          expect(find.text('sự hiểu lầm giữa hai bên'), findsOneWidget);
          expect(tester.takeException(), isNull, reason: 'mặt sau $size');
          await tester.tapAt(tester.getTopLeft(find.byType(FlashCardWidget)) + const Offset(8, 60));
          await pumpDb(tester);
        }
      });
    }

    testWidgets('chủ đề trống không báo hoàn thành', (tester) async {
      await show(tester, const FlashCardScreen(topicId: 3));
      expect(find.text('Chưa có từ nào'), findsOneWidget);
      expect(find.text('Bạn đã hoàn thành!'), findsNothing);
    });
  });

  group('luyện tập', () {
    /// Trả lời câu đang hiện, đúng hoặc sai, rồi bấm Tiếp tục.
    Future<Exercise> solve(WidgetTester tester, {bool right = true}) async {
      final exercise = tester.widget<ExerciseView>(find.byType(ExerciseView)).state.current;
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await tester.pump(const Duration(milliseconds: 100));
      }

      if (exercise.kind != ExerciseKind.introduce) {
        if (!right) {
          await tap(find.text('Mình không nhớ'));
        } else if (exercise.kind.isTyped) {
          await tester.enterText(find.byType(TextField), exercise.answer);
          await tester.pump();
          await tap(find.text('Kiểm tra'));
        } else if (exercise.kind == ExerciseKind.arrange) {
          final left = [...exercise.options];
          for (final word in exercise.answer.split(' ')) {
            final i = left.indexOf(word);
            left[i] = '';
            // Chữ trong hàng chờ luôn nằm sau các chữ đã xếp
            await tap(find.text(word).last);
          }
          await tap(find.text('Kiểm tra'));
        } else {
          await tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(exercise.answer)));
        }
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text(right ? 'Đúng rồi!' : 'Chưa đúng. Đáp án là:'), findsOneWidget, reason: '${exercise.kind}');
        expect(tester.takeException(), isNull, reason: '${exercise.kind}');
      }
      await tap(find.text('Tiếp tục'));
      await pumpDb(tester);
      return exercise;
    }

    for (final style in [AppStyle.classic, AppStyle.terrace]) {
      testWidgets('${style.name}: làm hết phiên trên máy nhỏ, chữ to, qua đủ kiểu bài', (tester) async {
        await tester.runAsync(() async {
          await injector<AppearanceCubit>().selectStyle(style);
          for (final (w, m) in const [('decision', 'quyết định'), ('window', 'cửa sổ'), ('teacher', 'giáo viên')]) {
            await db.cards.addCard(word: w, meaning: m, type: 'noun', topicId: 1);
          }
        });
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final kinds = <ExerciseKind>{};
        for (var session = 0; session < 3; session++) {
          await show(tester, PracticeScreen(key: ValueKey(session), topicId: 1));
          tester.view.physicalSize = const Size(320, 568);
          await pumpDb(tester);
          for (var i = 0; i < 20 && find.byType(ExerciseView).evaluate().isNotEmpty; i++) {
            kinds.add((await solve(tester)).kind);
          }
          expect(find.text('Đúng 3/3 từ'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        expect(kinds, ExerciseKind.values.toSet());
      });
    }

    testWidgets('trả lời sai thì hỏi lại, cuối phiên luyện lại từ sai', (tester) async {
      final id = await tester.runAsync(() => db.cards.addCard(word: 'curious', meaning: 'tò mò', type: 'adj'));
      await show(tester, const PracticeScreen());
      await solve(tester); // giới thiệu từ mới
      await solve(tester, right: false);
      for (var i = 0; i < 12 && find.byType(ExerciseView).evaluate().isNotEmpty; i++) {
        await solve(tester);
      }
      expect(find.text('Đúng 0/1 từ'), findsOneWidget);
      expect(await tester.runAsync(db.reviewCount), 1);
      expect((await tester.runAsync(() => db.card(id!)))!['streak'], 0);
      await tester.tap(find.text('Luyện lại 1 từ làm sai'));
      await pumpDb(tester);
      expect(find.byType(ExerciseView), findsOneWidget);
    });

    testWidgets('từ trang chủ vào đặt câu, lưu rồi thấy ở chi tiết từ, xoá và hoàn tác', (tester) async {
      final id = await tester.runAsync(() => db.cards.addCard(word: 'decision', meaning: 'quyết định', type: 'noun'));
      await show(tester, const HomeScreen());
      await tester.ensureVisible(find.text('Đặt câu'));
      await pumpDb(tester);
      await tester.tap(find.text('Đặt câu'));
      await pumpDb(tester);
      expect(find.text('Câu mẫu'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'I like it very much.');
      await pumpDb(tester);
      await tester.tap(find.text('Lưu câu'), warnIfMissed: false);
      await pumpDb(tester);
      expect(await tester.runAsync(() => db.sentences.ofCard(id!)), isEmpty); // chưa dùng từ

      expect(find.text('Bỏ qua từ này'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 330);
      dictionary.notFound = true;
      await tester.enterText(find.byType(TextField), 'We made two decisions todya.');
      await pumpDb(tester);
      expect(find.text('Bỏ qua từ này'), findsNothing);
      // Bàn phím đang mở vẫn thấy lời nhắc chính tả nằm trên nút lưu
      final warning = find.textContaining('todya. Bạn xem lại');
      expect(tester.getBottomLeft(warning).dy, lessThan(tester.getTopLeft(find.text('Lưu câu')).dy));
      dictionary.notFound = false;
      await tester.enterText(find.byType(TextField), 'We made two decisions today.');
      await pumpDb(tester);
      expect(warning, findsNothing);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.tap(find.text('Lưu câu'));
      await pumpDb(tester);
      expect(find.text('Đã lưu câu của bạn'), findsOneWidget);
      await tester.tap(find.text('Xong'));
      await pumpDb(tester);
      expect(find.text('Bạn đã đặt được 1 câu!'), findsOneWidget);
      await tester.tap(find.text('Trở về'));
      await pumpDb(tester);

      await show(tester, WordDetailScreen(cardId: id!));
      await reveal(tester, 'We made two decisions today.');
      await tester.ensureVisible(find.byTooltip('Xoá câu này'));
      await tester.tap(find.byTooltip('Xoá câu này'));
      await pumpDb(tester);
      expect(find.text('We made two decisions today.'), findsNothing);
      await tester.tap(find.text('Hoàn tác'));
      await pumpDb(tester);
      expect(find.text('We made two decisions today.'), findsOneWidget);
    });

    testWidgets('chủ đề: nút Học cho chọn ba cách học', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo', topicId: 1));
      for (final (mode, screen) in const [
        ('Lật thẻ', FlashCardScreen), ('Làm bài tập', PracticeScreen), ('Đặt câu', UseWordScreen), //
      ]) {
        await show(tester, TopicWordsScreen(key: ValueKey(mode), initialTopicId: 1));
        await tester.tap(find.text('Học'));
        await pumpDb(tester);
        await tester.tap(find.text(mode));
        await pumpDb(tester);
        expect(find.byType(screen), findsOneWidget);
      }
    });
  });

  testWidgets('trang chủ: người mới thấy lời mời thêm từ, có từ thì thấy nút ôn', (tester) async {
    await show(tester, const HomeScreen());
    expect(find.text('Thêm từ đầu tiên'), findsOneWidget);
    expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.light);
    expect(find.text('Bắt đầu ôn tập'), findsNothing);

    await tester.tap(find.text('Thêm từ đầu tiên'));
    await pumpDb(tester);
    await tester.enterText(find.byType(TextField).first, 'cat');
    await tester.enterText(find.byType(TextField).last, 'mèo');
    await pumpDb(tester);
    await tester.tap(find.text('Thêm từ ✨'));
    await pumpDb(tester);
    expect(find.text('Thêm từ đầu tiên'), findsNothing);
    expect(find.text('Bắt đầu ôn tập'), findsOneWidget);
  });

  testWidgets('thêm hai từ liền nhau rồi đóng sheet thì trang chủ cập nhật', (tester) async {
    await show(tester, const HomeScreen());
    await tester.tap(find.text('Thêm từ đầu tiên'));
    await pumpDb(tester);
    for (final (word, meaning) in [('cat', 'mèo'), ('dog', 'chó')]) {
      await tester.enterText(find.byType(TextField).first, word);
      await tester.enterText(find.byType(TextField).last, meaning);
      await pumpDb(tester);
      await tester.ensureVisible(find.text('Lưu và thêm từ khác'));
      await tester.tap(find.text('Lưu và thêm từ khác'));
      await pumpDb(tester);
      expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, isEmpty);
    }
    expect(find.text('Đã thêm “dog”. Lần này: 2 từ'), findsOneWidget);
    await tester.tapAt(const Offset(200, 5)); // chạm ra ngoài để đóng
    await pumpDb(tester);
    expect(find.text('2 từ đang chờ'), findsOneWidget);
    // Thêm từ chưa phải là học
    expect(find.text('Đã học 0/10 từ mới'), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('mục tiêu hôm nay: hết từ mới thì mời thêm từ, máy nhỏ không tràn', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 3; i++) {
        await db.cards.reviewCard(cardId: await db.cards.addCard(word: 'w$i', meaning: 'm'), rating: 5);
      }
    });
    await show(tester, const HomeScreen());
    expect(find.text('Đã học 3/10 từ mới'), findsOneWidget);
    expect(find.text('Còn thiếu 7 từ. Thêm từ mới để học tiếp nhé.'), findsOneWidget);
    expect(find.text('3/3'), findsOneWidget);
    tester.view.physicalSize = const Size(320, 568);
    await pumpDb(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hết từ mới hôm nay thì vẫn học thêm được', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 12; i++) {
        final id = await db.cards.addCard(word: 'w$i', meaning: 'm');
        if (i < 10) await db.cards.reviewCard(cardId: id, rating: 5);
      }
    });
    await show(tester, const HomeScreen());
    expect(find.text('Còn 2 từ mới để dành cho những ngày sau.'), findsOneWidget);
    expect(find.text('Đã học 10/10 từ mới'), findsOneWidget);
    expect(find.text('Bạn đã hoàn thành mục tiêu! 🎉'), findsOneWidget);
    expect(find.text('Bắt đầu ôn tập'), findsNothing);
    await tester.tap(find.text('Học thêm từ mới'));
    await pumpDb(tester);
    expect(find.text('1/2'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.textContaining('Đã nhớ'));
      await pumpDb(tester);
    }
    await tester.tap(find.text('Trở về'));
    await pumpDb(tester);
    expect(find.text('Học thêm từ mới'), findsNothing);
    expect(find.text('Đã học 12/10 từ mới'), findsOneWidget);
  });

  testWidgets('mở lại app thì trang chủ tính lại số liệu', (tester) async {
    late int id;
    await tester.runAsync(() async {
      id = await db.cards.addCard(word: 'cat', meaning: 'mèo');
      await db.cardDao.reviewCard(cardId: id, rating: 5);
    });
    await show(tester, const HomeScreen());
    expect(find.text('Bắt đầu ôn tập'), findsNothing);

    await tester.runAsync(() => db.makeDue(id)); // sang ngày hôm sau
    for (final s in [
      AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused,
      AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await pumpDb(tester);
    expect(find.text('Bắt đầu ôn tập'), findsOneWidget);
  });

  testWidgets('tạo chủ đề trùng tên thì báo ngay trong hộp thoại', (tester) async {
    await show(tester, const HomeScreen());
    await tester.tap(find.text('Chủ đề'));
    await pumpDb(tester);
    await tester.tap(find.byType(AddTopicCard));
    await pumpDb(tester);
    await tester.enterText(find.byType(TextField).last, 'du lịch');
    await tester.tap(find.text('Tạo chủ đề'));
    await pumpDb(tester);
    expect(find.text('Bạn đã có chủ đề tên này rồi.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Phỏng vấn');
    await tester.pump();
    expect(find.text('Bạn đã có chủ đề tên này rồi.'), findsNothing);
    await tester.tap(find.text('Tạo chủ đề'));
    await pumpDb(tester);
    expect(find.text('Phỏng vấn'), findsOneWidget);
  });

  group('bàn phím', () {
    bool isTyping(WidgetTester tester) => tester.testTextInput.isVisible;

    Future<void> openTopics(WidgetTester tester) async {
      await show(tester, const HomeScreen());
      await tester.tap(find.text('Chủ đề'));
      await pumpDb(tester);
    }

    Future<void> type(WidgetTester tester, [Finder? field]) async {
      await tester.tap(field ?? find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await pumpDb(tester);
      expect(isTyping(tester), isTrue);
    }

    testWidgets('tab chủ đề: thanh menu đứng yên, chạm ngoài hoặc kéo thì đóng', (tester) async {
      await openTopics(tester);
      final bar = tester.getRect(find.byType(CustomBottomNav));
      await type(tester);
      expect(tester.getRect(find.byType(CustomBottomNav)), bar);

      await tester.tapAt(const Offset(5, 300)); // lề trống
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);

      await type(tester);
      await tester.drag(find.byType(GridView), const Offset(0, -60));
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);
    });

    testWidgets('tab chủ đề: hàng cuối cuộn lên được trên bàn phím', (tester) async {
      await openTopics(tester);
      await type(tester);
      final grid = tester.state<ScrollableState>(
          find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable)));
      grid.position.jumpTo(grid.position.maxScrollExtent);
      await pumpDb(tester);
      expect(tester.getBottomLeft(find.byType(TopicCard).last).dy, lessThanOrEqualTo(844 - 336));
    });

    testWidgets('mở chủ đề khi đang tìm rồi quay lại thì bàn phím không bật lại', (tester) async {
      await openTopics(tester);
      await type(tester);
      await tester.tap(find.text('Bộ từ có sẵn'));
      tester.view.viewInsets = FakeViewPadding.zero;
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);
      await tester.tap(find.byTooltip('Trở về'));
      await pumpDb(tester);
      expect(find.byType(WordPacksScreen), findsNothing);
      expect(isTyping(tester), isFalse);
    });

    testWidgets('danh sách từ: cất nút thêm khi gõ, chạm ngoài thì đóng và hiện lại', (tester) async {
      await show(tester, const TopicWordsScreen(initialTopicId: 1, initialTopicName: 'Giao tiếp'));
      await type(tester);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tester.tapAt(const Offset(5, 300));
      tester.view.viewInsets = FakeViewPadding.zero;
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('hộp thêm chủ đề: chạm chỗ trống trong hộp chỉ đóng bàn phím', (tester) async {
      await openTopics(tester);
      await tester.tap(find.text('Thêm chủ đề'));
      await pumpDb(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await pumpDb(tester);
      expect(isTyping(tester), isTrue);
      await tester.tap(find.text('Tên chủ đề'));
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);
      expect(find.text('Tên chủ đề'), findsOneWidget);
    });

    testWidgets('bảng sửa hồ sơ: chạm chỗ trống thì đóng bàn phím', (tester) async {
      await show(tester, BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen()));
      await tester.tap(find.text('Cài đặt'));
      await pumpDb(tester);
      await tester.tap(find.byTooltip('Sửa'));
      await pumpDb(tester);
      await type(tester);
      await tester.tap(find.text('Chọn ảnh đại diện'));
      await pumpDb(tester);
      expect(isTyping(tester), isFalse);
    });
  });

  group('bộ từ có sẵn', () {
    testWidgets('người mới chọn bộ từ ở trang chủ, bỏ một từ rồi thêm', (tester) async {
      await show(tester, const HomeScreen());
      await tester.ensureVisible(find.text('Chọn bộ từ có sẵn'));
      await tester.tap(find.text('Chọn bộ từ có sẵn'));
      await pumpDb(tester);
      expect(find.byType(WordPackTile), findsNWidgets(4));
      await tester.tap(find.text('Du lịch'));
      await pumpDb(tester);
      expect(find.text('Thêm 50 từ'), findsOneWidget);
      await tester.tap(find.text('Hành lý của tôi nặng quá.'));
      await pumpDb(tester);
      await tester.tap(find.text('Thêm 49 từ'));
      await pumpDb(tester);
      expect(find.textContaining('Đã thêm 49 từ vào chủ đề Du lịch'), findsOneWidget);
      expect(find.byType(WordPacksScreen), findsNothing);
      expect(find.text('Chọn bộ từ có sẵn'), findsNothing);
      final words = [for (final c in (await tester.runAsync(() => db.cards.getCards()))!) c['word']];
      expect(words, hasLength(49));
      expect(words, isNot(contains('luggage')));
    });

    testWidgets('màn giới thiệu từ mới hiện câu mẫu kèm bản dịch', (tester) async {
      await tester.runAsync(() => db.cards.addCard(
          word: 'luggage', meaning: 'hành lý', type: 'noun', example: 'My luggage is too heavy.'));
      await show(tester, const PracticeScreen());
      expect(find.text('Từ mới, bạn xem qua nhé'), findsOneWidget);
      expect(find.text('My luggage is too heavy.', findRichText: true), findsOneWidget);
      expect(find.text('Hành lý của tôi nặng quá.'), findsOneWidget);
    });

    testWidgets('chủ đề trống mời thêm đúng bộ từ của nó', (tester) async {
      final id = (await tester.runAsync(() => db.cards.findTopicId('Công việc')))!;
      await show(tester, TopicWordsScreen(initialTopicId: id, initialTopicName: 'Công việc'));
      await tester.tap(find.text('Xem bộ từ có sẵn'));
      await pumpDb(tester);
      expect(find.text('deadline', findRichText: true), findsNothing);
      expect(find.textContaining('deadline', findRichText: true), findsWidgets);
      await tester.tap(find.text('Bỏ chọn tất cả'));
      await pumpDb(tester);
      await tester.tap(find.text('Hạn chót là thứ Sáu tuần sau.'));
      await pumpDb(tester);
      await tester.tap(find.text('Thêm 1 từ'));
      await pumpDb(tester);
      expect(find.text('deadline'), findsOneWidget);
      expect(find.text('Xem bộ từ có sẵn'), findsNothing);
    });

    testWidgets('chủ đề không có bộ từ thì không mời', (tester) async {
      final id = (await tester.runAsync(() => db.cards.findTopicId('Đời sống')))!;
      await show(tester, TopicWordsScreen(initialTopicId: id, initialTopicName: 'Đời sống'));
      expect(find.textContaining('Chưa có từ nào'), findsOneWidget);
      expect(find.text('Xem bộ từ có sẵn'), findsNothing);
    });

    testWidgets('máy nhỏ, chữ to gấp đôi không tràn', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await show(tester, const WordPacksScreen(only: WordPackId.academic));
      tester.view.physicalSize = const Size(320, 568);
      await pumpDb(tester);
      expect(find.byType(PackWordTile), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await show(tester, const WordPacksScreen());
      tester.view.physicalSize = const Size(320, 568);
      await pumpDb(tester);
      expect(find.byType(WordPackTile), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('nhấn giữ chủ đề thì hiện nút xoá và sửa, sửa được tên', (tester) async {
    await show(tester, const HomeScreen());
    await tester.tap(find.text('Chủ đề'));
    await pumpDb(tester);
    expect(find.byTooltip('Sửa chủ đề'), findsNothing);
    await tester.longPress(find.text('Giao tiếp'));
    await pumpDb(tester);
    expect(find.byTooltip('Xoá chủ đề'), findsWidgets);
    await tester.tap(find.byTooltip('Sửa chủ đề').first);
    await pumpDb(tester);
    await tester.enterText(find.byType(TextField).last, 'Phỏng vấn');
    await tester.tap(find.text('Lưu'));
    await pumpDb(tester);
    expect(find.text('Phỏng vấn'), findsOneWidget);
    expect(find.text('Giao tiếp'), findsNothing);
    expect(find.byTooltip('Xoá chủ đề'), findsNothing);
  });

  group('cài đặt', () {
    Future<void> openSettings(WidgetTester tester) async {
      await show(
        tester,
        BlocProvider(
          create: (_) => LocaleBloc(injector<AppSettingsRepository>()),
          child: const HomeScreen(),
        ),
      );
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await pumpDb(tester);
    }

    testWidgets('bật tắt nhắc học, và báo khi chưa được cấp quyền', (tester) async {
      await openSettings(tester);
      notifications.isAllowed = false;
      await tester.tap(find.byType(Switch));
      await pumpDb(tester);
      expect(find.textContaining('Thông báo đang bị tắt'), findsOneWidget);
      expect(find.text('Giờ nhắc'), findsNothing);

      notifications.isAllowed = true;
      await tester.tap(find.byType(Switch));
      await pumpDb(tester);
      expect(find.textContaining('Thông báo đang bị tắt'), findsNothing);
      expect(find.text('Giờ nhắc'), findsOneWidget);
      expect(notifications.scheduled, isNotEmpty);

      await tester.tap(find.byType(Switch));
      await pumpDb(tester);
      expect(notifications.scheduled, isEmpty);
    });

    testWidgets('sao lưu ra file rồi nhập lại vào máy trống', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo', topicId: 1));
      await openSettings(tester);
      await tester.ensureVisible(find.text('Sao lưu ra file'));
      await tester.tap(find.text('Sao lưu ra file'));
      await pumpDb(tester);
      expect(find.text('Đã lưu 1 từ vào file.'), findsOneWidget);

      await tester.runAsync(() async => (await db.app.database).delete('Cards'));
      await tester.tap(find.text('Nhập từ file'));
      await pumpDb(tester);
      expect(find.text('• cat: mèo'), findsOneWidget);
      await tester.tap(find.text('Nhập'));
      await pumpDb(tester);
      expect(find.text('Đã thêm 1 từ.'), findsOneWidget);
      expect(await tester.runAsync(() => db.cardDao.getCards()), hasLength(1));
    });

    testWidgets('lấy lại từ lỡ xoá từ bản tự sao lưu', (tester) async {
      await tester.runAsync(() async {
        await injector<AppSettingsRepository>().saveNickname('An');
        await db.cards.addCard(word: 'cat', meaning: 'mèo', topicId: 1);
        await db.cards.addCard(word: 'dog', meaning: 'chó');
        await injector<BackupRepository>().autoBackup();
        await (await db.app.database).delete('Cards', where: "word = 'cat'");
      });
      await openSettings(tester);
      await pumpDb(tester);
      expect(find.textContaining('Gần nhất:'), findsOneWidget);
      await tester.ensureVisible(find.text('Tự sao lưu'));
      await tester.tap(find.text('Tự sao lưu'));
      await pumpDb(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('2 từ'));
      await pumpDb(tester);
      await tester.tap(find.text('Nhập'));
      await pumpDb(tester);
      expect(find.text('Đã thêm 1 từ. Bỏ qua 1 từ đã có.'), findsOneWidget);
      expect(await tester.runAsync(() => db.cardDao.getCards()), hasLength(2));
    });

    testWidgets('chọn nhầm file thì báo rõ, không đổi dữ liệu', (tester) async {
      files.content = Uint8List.fromList([0xFF, 0xD8, 0xFF]);
      await openSettings(tester);
      await tester.ensureVisible(find.text('Nhập từ file'));
      await tester.tap(find.text('Nhập từ file'));
      await pumpDb(tester);
      expect(find.textContaining('Không đọc được file'), findsOneWidget);
    });
  });

  group('giao diện', () {
    Future<void> useStyle(WidgetTester tester, AppStyle style) =>
        tester.runAsync(() => injector<AppearanceCubit>().selectStyle(style));

    testWidgets('chọn từ Cài đặt rồi quay về trang chủ thấy cảnh', (tester) async {
      await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo'));
      await show(tester, BlocProvider(create: (_) => LocaleBloc(injector()), child: const HomeScreen()));
      expect(find.byType(SceneView), findsNothing);
      await tester.tap(find.text('Cài đặt').last);
      await pumpDb(tester);
      await tester.tap(find.text('Giao diện và widget'));
      await pumpDb(tester);
      await tester.tap(find.text('Ruộng bậc thang'));
      await pumpDb(tester);
      expect(await tester.runAsync(() => injector<AppSettingsRepository>().getAppStyle()), 'terrace');
      expect(SystemChrome.latestStyle!.statusBarIconBrightness, Brightness.dark);
      await tester.tap(find.byTooltip('Trở về'));
      await pumpDb(tester);
      await tester.tap(find.text('Trang chủ'));
      await pumpDb(tester);
      expect(find.byType(SceneView), findsOneWidget);
      expect(find.text('0/10'), findsWidgets);
      await tester.tap(find.byTooltip('Đổi giao diện'));
      await pumpDb(tester);
      await tester.tap(find.text('Đêm hoa đăng'));
      await pumpDb(tester);
      expect(injector<AppearanceCubit>().state.style, AppStyle.riverNight);
    });

    testWidgets('lọc từ, học từ lưới từ rồi số liệu cập nhật', (tester) async {
      await tester.runAsync(() async {
        await db.cards.reviewCard(cardId: await db.cards.addCard(word: 'dog', meaning: 'chó'), rating: 5);
        await db.cards.addCard(word: 'cat', meaning: 'mèo');
      });
      await useStyle(tester, AppStyle.terrace);
      await show(tester, const HomeScreen());
      expect(find.text('dog'), findsOneWidget);
      await tester.tap(find.text('Cần học'));
      await pumpDb(tester);
      expect(find.text('dog'), findsNothing);
      await tester.ensureVisible(find.text('Bắt đầu ôn tập'));
      await tester.tap(find.text('Bắt đầu ôn tập'));
      await pumpDb(tester);
      await tester.tap(find.textContaining('Đã nhớ'));
      await pumpDb(tester);
      await tester.tap(find.text('Trở về'));
      await pumpDb(tester);
      expect(find.text('Bạn đã học hết phần hôm nay.'), findsOneWidget);
      expect(find.text('2/10'), findsWidgets);
    });

    testWidgets('bật tắt, kéo đổi thứ tự và khôi phục widget', (tester) async {
      await show(tester, const AppearanceScreen());
      await reveal(tester, 'Khôi phục mặc định');
      final cubit = injector<AppearanceCubit>();
      await tester.tap(find.text('Cây từ vựng'));
      await pumpDb(tester);
      expect(cubit.state.layout.visible, contains(HomeWidgetType.tree));
      final handle = find.byIcon(Icons.drag_indicator_rounded).first;
      await tester.ensureVisible(handle);
      await pumpDb(tester);
      final gesture = await tester.startGesture(tester.getCenter(handle));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await pumpDb(tester);
      expect(cubit.state.layout.order, isNot(HomeLayout.classicDefault.order));
      await reveal(tester, 'Khôi phục mặc định');
      await tester.tap(find.text('Khôi phục mặc định'));
      await pumpDb(tester);
      expect(cubit.state.layout, HomeLayout.classicDefault);
    });

    testWidgets('thêm được widget ra màn hình chính nếu máy cho phép', (tester) async {
      phoneWidgets.pinnable = true;
      await show(tester, const AppearanceScreen());
      await reveal(tester, 'Từ của bạn');
      await tester.tap(find.text('Từ của bạn'));
      await pumpDb(tester);
      expect(phoneWidgets.pinned, [PhoneWidget.word]);
    });

    testWidgets('máy không cho thêm từ app thì chỉ hướng dẫn', (tester) async {
      await show(tester, const AppearanceScreen());
      await reveal(tester, 'Từ của bạn');
      expect(find.textContaining('Chạm giữ màn hình chính'), findsOneWidget);
      await tester.tap(find.text('Từ của bạn'));
      await pumpDb(tester);
      expect(phoneWidgets.pinned, isEmpty);
    });

    testWidgets('chạm widget thì mở đúng từ, hoặc vào ôn tập mà không mở chồng', (tester) async {
      final id = await tester.runAsync(() => db.cards.addCard(word: 'cat', meaning: 'mèo'));
      phoneWidgets.action = 'word:$id';
      await show(tester, const HomeScreen());
      expect(find.byType(WordDetailScreen), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await pumpDb(tester);

      // Đang mở màn khác vẫn vào ôn; đang ôn rồi thì không mở thêm lần nữa
      phoneWidgets
        ..action = 'word:$id'
        ..tap!();
      await pumpDb(tester);
      for (var i = 0; i < 2; i++) {
        phoneWidgets
          ..action = 'review'
          ..tap!();
        await pumpDb(tester);
        expect(find.byType(FlashCardScreen, skipOffstage: false), findsOneWidget);
      }
    });

    testWidgets('tắt hết widget thì có nút chọn lại', (tester) async {
      await tester.runAsync(() async {
        await db.cards.addCard(word: 'cat', meaning: 'mèo');
        for (final type in HomeLayout.classicDefault.visible) {
          await injector<AppearanceCubit>().toggleWidget(type);
        }
      });
      await show(tester, const HomeScreen());
      await tester.tap(find.text('Chọn widget'));
      await pumpDb(tester);
      expect(find.byType(AppearanceScreen), findsOneWidget);
    });

    for (final style in AppStyle.values) {
      testWidgets('${style.name}: máy nhỏ, chữ to không tràn', (tester) async {
        await tester.runAsync(() async {
          for (var i = 0; i < 14; i++) {
            final id = await db.cards.addCard(word: i == 0 ? 'internationalization' : 'word$i', meaning: 'm');
            if (i > 11) await db.cards.reviewCard(cardId: id, rating: 5);
          }
          final cubit = injector<AppearanceCubit>();
          await cubit.selectStyle(style);
          for (final type in {...cubit.state.layout.hidden}) {
            await cubit.toggleWidget(type);
          }
        });
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        for (final home in const [HomeScreen(), AppearanceScreen()]) {
          await show(tester, home);
          tester.view.physicalSize = const Size(320, 568);
          await pumpDb(tester);
          expect(tester.takeException(), isNull);
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
          await pumpDb(tester);
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  testWidgets('từ bắt đầu bằng emoji: mở bảng sửa từ không lỗi', (tester) async {
    final id = (await tester.runAsync(() => db.cards.addCard(word: '🍎 apple', meaning: 'táo')))!;
    await show(tester, WordDetailScreen(cardId: id));
    await tester.tap(find.byIcon(Icons.edit).first);
    await pumpDb(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('🍎'), findsOneWidget);
  });

  testWidgets('từ bắt đầu bằng emoji: bài nhìn nghĩa viết từ không lỗi', (tester) async {
    const word = StudyWord(id: 1, word: '🍎 apple', meaning: 'táo');
    await show(
      tester,
      Scaffold(
        body: BlocProvider(
          create: (_) => injector<PracticeCubit>(),
          child: const ExerciseView(
            state: PracticeState(
              status: PracticeStatus.active,
              words: [word],
              exercises: [Exercise(kind: ExerciseKind.typeWord, word: word, answer: '🍎 apple')],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('🍎'), findsOneWidget);
  });

  testWidgets('không mở được dữ liệu: có lời báo và nút thử lại, máy nhỏ không tràn', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    var retries = 0;
    await tester.pumpWidget(StartupErrorApp(onRetry: () => retries++));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    expect(retries, 1);
    expect(tester.takeException(), isNull);
  });

  for (final isMissing in [true, false]) {
    testWidgets('còn bản tự sao lưu thì mời khôi phục, máy nhỏ không tràn (mất: $isMissing)', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      var restores = 0;
      var others = 0;
      await tester.pumpWidget(StartupErrorApp(
        backup: AutoBackup(path: '', time: DateTime(2026, 12, 28, 14, 30), words: 120),
        isMissing: isMissing,
        onRestore: () async {
          restores++;
          throw Exception('disk full');
        },
        onRetry: () => others++,
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('120'), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not restore'), findsOneWidget);
      await tester.ensureVisible(find.byType(TextButton));
      await tester.tap(find.byType(TextButton));
      expect((restores, others), (1, 1));
      expect(tester.takeException(), isNull);
    });
  }
}
