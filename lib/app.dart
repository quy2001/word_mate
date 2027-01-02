import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/style_reveal.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/domain/repositories/backup_repository.dart';
import 'package:word_mate/domain/services/study_reminder.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/home_widget/home_widget_sync.dart';
import 'package:word_mate/presentation/keyboard.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_bloc.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_event.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_state.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/router.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppLifecycleListener _lifecycle;
  final _appearance = injector<AppearanceCubit>();
  final _homeWidget = injector<HomeWidgetSync>();
  late final StreamSubscription<AppearanceState> _styleChanges;
  final _loading = EasyLoading.init();
  Timer? _styleTimer;
  Timer? _backupTimer;

  @override
  void initState() {
    super.initState();
    final reminder = injector<StudyReminder>();
    final backup = injector<BackupRepository>();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        reminder.sync();
        backup.autoBackup();
      },
      onInactive: _homeWidget.sync,
      onResume: () {
        _followClock();
        _homeWidget.syncSoon();
      },
    );
    reminder.sync();
    // Đọc toàn bộ dữ liệu nên đợi trang chủ hiện xong, khỏi bắt nó xếp hàng chờ
    _backupTimer = Timer(const Duration(seconds: 4), backup.autoBackup);
    // Vẽ sẵn ảnh cho widget khi app đã lên hình, và mỗi khi đổi giao diện
    _homeWidget.syncSoon();
    _styleChanges = _appearance.stream.listen((_) => _homeWidget.syncSoon());
    _followClock();
  }

  /// Đổi giao diện khi sang buổi khác, kể cả khi app đang mở.
  void _followClock() {
    _appearance.refreshClock();
    _styleTimer?.cancel();
    final now = DateTime.now();
    _styleTimer = Timer(AppStyle.nextChange(now).difference(now), _followClock);
  }

  @override
  void dispose() {
    _styleTimer?.cancel();
    _backupTimer?.cancel();
    _styleChanges.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    /// Initialize EasyLoading settings
    EasyLoading.instance
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.light
      ..maskType = EasyLoadingMaskType.black
      ..dismissOnTap = false
      ..indicatorColor = Colors.white
      ..textStyle = const TextStyle(fontFamily: AppPalette.fontFamily, fontSize: 15, color: Colors.black)
      ..backgroundColor = Colors.black54;

    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleBloc>(create: (_) => injector<LocaleBloc>()..add(LoadLocaleEvent())),
        BlocProvider<AppearanceCubit>.value(value: _appearance),
      ],
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (context, localeState) {
          return ScreenFit(
            child: BlocSelector<AppearanceCubit, AppearanceState, AppStyle>(
              selector: (state) => state.style,
              builder: (context, style) => MaterialApp.router(
              title: 'Word Mate',
              theme: AppPalette.of(style).themeData,
              themeAnimationStyle: AnimationStyle.noAnimation,
              routerConfig: AppRouter.router,
              debugShowCheckedModeBanner: false,
              scrollBehavior: const AppScrollBehavior(),
              builder: (context, child) => KeyboardDismisser(child: StyleReveal(child: _loading(context, child))),
              locale: localeState.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
            ),
          );
        },
      ),
    );
  }
}
