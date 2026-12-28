import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';

class AppearanceState extends Equatable {
  /// Giao diện đang hiện.
  final AppStyle style;

  /// Tự đổi giao diện theo giờ trong ngày.
  final bool followsClock;
  final HomeLayout classicLayout;
  final HomeLayout sceneLayout;

  const AppearanceState({
    this.style = AppStyle.classic,
    this.followsClock = false,
    this.classicLayout = HomeLayout.classicDefault,
    this.sceneLayout = HomeLayout.sceneDefault,
  });

  HomeLayout get layout => style.hasScene ? sceneLayout : classicLayout;

  AppearanceState copyWith({
    AppStyle? style,
    bool? followsClock,
    HomeLayout? classicLayout,
    HomeLayout? sceneLayout,
  }) =>
      AppearanceState(
        style: style ?? this.style,
        followsClock: followsClock ?? this.followsClock,
        classicLayout: classicLayout ?? this.classicLayout,
        sceneLayout: sceneLayout ?? this.sceneLayout,
      );

  @override
  List<Object?> get props => [style, followsClock, classicLayout, sceneLayout];
}

class AppearanceCubit extends Cubit<AppearanceState> {
  static const _auto = 'auto';

  final AppSettingsRepository _settings;
  final DateTime Function() _now;

  AppearanceCubit(this._settings, {DateTime Function() now = DateTime.now})
      : _now = now,
        super(const AppearanceState());

  Future<void> load() async {
    final saved = await _settings.getAppStyle();
    final followsClock = saved == _auto;
    emit(AppearanceState(
      style: followsClock
          ? AppStyle.at(_now())
          : AppStyle.values.asNameMap()[saved] ?? AppStyle.classic,
      followsClock: followsClock,
      classicLayout: HomeLayout.decode(await _settings.getHomeLayout(scene: false), scene: false),
      sceneLayout: HomeLayout.decode(await _settings.getHomeLayout(scene: true), scene: true),
    ));
  }

  Future<void> selectStyle(AppStyle style) async {
    emit(state.copyWith(style: style, followsClock: false));
    await _settings.saveAppStyle(style.name);
  }

  /// Tắt thì giữ nguyên giao diện đang hiện.
  Future<void> setFollowsClock(bool value) async {
    if (!value) return selectStyle(state.style);
    emit(state.copyWith(style: AppStyle.at(_now()), followsClock: true));
    await _settings.saveAppStyle(_auto);
  }

  void refreshClock() {
    if (state.followsClock) emit(state.copyWith(style: AppStyle.at(_now())));
  }

  Future<void> toggleWidget(HomeWidgetType type) => _saveLayout(state.layout.toggle(type));

  Future<void> moveWidget(int from, int to) => _saveLayout(state.layout.move(from, to));

  Future<void> resetLayout() =>
      _saveLayout(HomeLayout.defaultFor(scene: state.style.hasScene));

  Future<void> _saveLayout(HomeLayout layout) async {
    final scene = state.style.hasScene;
    emit(scene ? state.copyWith(sceneLayout: layout) : state.copyWith(classicLayout: layout));
    await _settings.saveHomeLayout(layout.encode(), scene: scene);
  }
}
