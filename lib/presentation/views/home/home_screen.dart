import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/core/utils/home_widget_channel.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_event.dart';
import 'package:word_mate/presentation/views/home/bloc/home_state.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/views/word_detail/word_detail_screen.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_screen.dart';
import 'package:word_mate/presentation/widgets/home/home_widget_list.dart';
import 'package:word_mate/presentation/widgets/home/scene_home.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';

import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/views/topics/topics_screen.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_bloc.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_event.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/custom_bottom_nav.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_bloc.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_state.dart';
import 'package:word_mate/presentation/widgets/shimmer.dart';
import 'package:word_mate/presentation/views/settings/settings_screen.dart';
import 'package:word_mate/presentation/views/flash_card/flash_card_screen.dart';
import 'package:word_mate/presentation/views/practice/practice_screen.dart';
import 'package:word_mate/presentation/views/stats/stats_screen.dart';
import 'package:word_mate/presentation/views/use_word/use_word_screen.dart';
import 'package:word_mate/presentation/views/add_word/add_word_bottom_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _addWord(BuildContext context) async {
    final homeBloc = context.read<HomeBloc>();
    final topicsBloc = context.read<TopicsBloc>();
    final added = await showAddWordBottomSheet(context);
    if (added != true || homeBloc.isClosed) return;
    homeBloc.add(LoadHomeDataEvent());
    topicsBloc.add(LoadTopicsEvent());
  }

  Future<void> _choosePack(BuildContext context) async {
    final homeBloc = context.read<HomeBloc>();
    final topicsBloc = context.read<TopicsBloc>();
    final added = await Navigator.of(context).push(WordPacksScreen.route());
    if (added != true || homeBloc.isClosed) return;
    homeBloc.add(LoadHomeDataEvent());
    topicsBloc.add(LoadTopicsEvent());
  }

  Future<void> _review(BuildContext context, {int extraNew = 0}) async {
    final homeBloc = context.read<HomeBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: FlashCardScreen.routeName),
        builder: (_) => FlashCardScreen(isReviewMode: true, extraNew: extraNew),
      ),
    );
    if (!homeBloc.isClosed) homeBloc.add(LoadHomeDataEvent());
  }

  /// Mở một phiên học rồi tính lại số liệu khi quay về.
  Future<void> _open(BuildContext context, Route<void> route) async {
    final homeBloc = context.read<HomeBloc>();
    await Navigator.of(context).push(route);
    if (!homeBloc.isClosed) homeBloc.add(LoadHomeDataEvent());
  }

  Future<void> _openWord(BuildContext context, int cardId) async {
    final homeBloc = context.read<HomeBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WordDetailScreen(cardId: cardId)),
    );
    // Từ có thể đã được sửa hoặc xoá ở màn chi tiết
    if (!homeBloc.isClosed) homeBloc.add(LoadHomeDataEvent());
  }

  @override
  Widget build(BuildContext context) {
    final hasScene = context.select((AppearanceCubit c) => c.state.style.hasScene);
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeBloc>(
          create: (context) => injector.get<HomeBloc>()..add(LoadHomeDataEvent()),
        ),
        BlocProvider<TopicsBloc>(
          create: (context) => injector.get<TopicsBloc>()..add(LoadTopicsEvent()),
        ),
        BlocProvider<BottomNavBloc>(
          create: (context) => injector.get<BottomNavBloc>(),
        ),
      ],
      child: Builder(
        builder: (context) {
          return BlocListener<BottomNavBloc, BottomNavState>(
            listenWhen: (previous, current) => previous.selectedIndex != current.selectedIndex,
            listener: (context, navState) {
              if (navState.selectedIndex == 0) {
                context.read<HomeBloc>().add(LoadHomeDataEvent());
              }
            },
            child: _WidgetActions(
              onReview: () => _review(context),
              onOpenWord: (id) => _openWord(context, id),
              child: _GoalCelebration(
              child: _RefreshOnResume(
              child: Scaffold(
              extendBody: true,
              // Bàn phím che thanh menu thay vì đẩy nó lên
              resizeToAvoidBottomInset: false,
              body: Stack(
                children: [
                  GradientBackground(
                    child: BlocBuilder<BottomNavBloc, BottomNavState>(
                    builder: (context, navState) => _TabSwitcher(
                      index: navState.selectedIndex,
                      builder: (context) {
                      switch (navState.selectedIndex) {
                        case 0:
                        return BlocBuilder<HomeBloc, HomeState>(
                          builder: (context, state) {
                            if (state.status == HomeStatus.initial ||
                                state.status == HomeStatus.loading) {
                              return const SafeArea(bottom: false, child: HomeShimmer());
                            }
                            if (state.status == HomeStatus.error) {
                              return SafeArea(
                                child: LoadErrorView(
                                  message: AppLocalizations.of(context)!.failedToLoadData,
                                  onRetry: () => context.read<HomeBloc>().add(LoadHomeDataEvent()),
                                ),
                              );
                            }

                            final actions = HomeActions(
                              addWord: () => _addWord(context),
                              choosePack: () => _choosePack(context),
                              review: () => _review(context),
                              learnMore: () => _review(context, extraNew: state.dailyGoal),
                              practice: () => _open(context, PracticeScreen.route()),
                              useWords: () => _open(context, UseWordScreen.route()),
                              openWord: (id) => _openWord(context, id),
                            );
                            if (hasScene) return SceneHome(state: state, actions: actions);

                            return SafeArea(
                              bottom: false,
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(0, 16.h, 0, 120.h),
                                child: HomeWidgetList(state: state, actions: actions),
                              ),
                            );
                          },
                        );
                      case 1:
                        return const SafeArea(bottom: false, child: TopicsView());
                      case 3:
                        return const SafeArea(bottom: false, child: StatsScreen());
                      case 4:
                        return const SafeArea(bottom: false, child: SettingsScreen());
                      default:
                        return const SizedBox.shrink();
                    }
                  },
                  ),
                ),
              ),
            // Floating Bottom Navigation & FAB
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 110.h,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    const CustomBottomNav(),
                    Positioned(
                      top: 4.h,
                      child: Pressable(
                        scale: 0.9,
                        child: Container(
                        width: 64.w,
                        height: 64.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [context.palette.fabColors.first, context.palette.fabColors.last],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: context.palette.fabColors.first.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: FloatingActionButton(
                          shape: const CircleBorder(),
                          tooltip: AppLocalizations.of(context)!.newWord,
                          onPressed: () => _addWord(context),
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                          focusElevation: 0,
                          hoverElevation: 0,
                          highlightElevation: 0,
                          child: Icon(Icons.add_rounded, color: context.palette.onAccent, size: 36.sp),
                        ),
                      ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
      ),
      ),
    );
        },
      ),
    );
  }
}

/// Mở đúng chỗ khi người dùng chạm vào widget ngoài màn hình chính.
class _WidgetActions extends StatefulWidget {
  final VoidCallback onReview;
  final ValueChanged<int> onOpenWord;
  final Widget child;

  const _WidgetActions({required this.onReview, required this.onOpenWord, required this.child});

  @override
  State<_WidgetActions> createState() => _WidgetActionsState();
}

class _WidgetActionsState extends State<_WidgetActions> {
  final _channel = injector<HomeWidgetChannel>();

  @override
  void initState() {
    super.initState();
    if (!_channel.isSupported) return;
    _channel.onAction(_handle);
    WidgetsBinding.instance.addPostFrameCallback((_) => _handle());
  }

  /// Đang ôn dở hoặc đang nhập dở trong bảng thêm, sửa từ thì giữ nguyên, không
  /// mở phần ôn chồng lên.
  bool _isBusy() {
    Route<dynamic>? top;
    Navigator.of(context).popUntil((route) {
      top ??= route;
      return true;
    });
    return top is PopupRoute ||
        const [FlashCardScreen.routeName, PracticeScreen.routeName, UseWordScreen.routeName]
            .contains(top?.settings.name);
  }

  Future<void> _handle() async {
    final String? action;
    try {
      action = await _channel.takeAction();
    } catch (e) {
      debugPrint('Home widget action error: $e');
      return;
    }
    if (action == null || !mounted) return;
    if (action.startsWith('word:')) {
      final id = int.tryParse(action.substring(5));
      if (id != null) widget.onOpenWord(id);
    } else if (action == 'review' && !_isBusy()) {
      widget.onReview();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Tab mới trượt nhẹ lên và hiện dần thay cho tab cũ.
class _TabSwitcher extends StatelessWidget {
  final int index;
  final WidgetBuilder builder;

  const _TabSwitcher({required this.index, required this.builder});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: Duration(milliseconds: context.reduceMotion ? 0 : 320),
        // Tab cũ biến mất nhanh để hai nội dung không chồng chữ lên nhau
        reverseDuration: Duration(milliseconds: context.reduceMotion ? 0 : 110),
        switchInCurve: Curves.easeOutCubic,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, if (current != null) current]),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.025), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(index), child: Builder(builder: builder)),
      );
}

/// Chúc mừng đúng lúc số từ đã học vừa chạm mục tiêu ngày.
class _GoalCelebration extends StatefulWidget {
  final Widget child;

  const _GoalCelebration({required this.child});

  @override
  State<_GoalCelebration> createState() => _GoalCelebrationState();
}

class _GoalCelebrationState extends State<_GoalCelebration> {
  /// Còn thiếu mục tiêu ở lần tải trước. Null khi chưa tải lần nào, để mở app lúc
  /// đã đạt sẵn thì không chúc mừng lại.
  bool? _wasShort;

  @override
  Widget build(BuildContext context) => BlocListener<HomeBloc, HomeState>(
        listenWhen: (_, state) => state.status == HomeStatus.loaded,
        listener: (context, state) {
          final isShort = state.todayLearnedCount < state.dailyGoal;
          if (_wasShort == true && !isShort && state.todayLearnedCount > _learned) Celebration.show(context);
          _wasShort = isShort;
          _learned = state.todayLearnedCount;
        },
        child: widget.child,
      );

  int _learned = 0;
}

/// Mở lại app (nhất là sang ngày mới) thì số từ cần ôn, mục tiêu và chuỗi ngày
/// phải được tính lại.
class _RefreshOnResume extends StatefulWidget {
  final Widget child;

  const _RefreshOnResume({required this.child});

  @override
  State<_RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends State<_RefreshOnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<HomeBloc>().add(LoadHomeDataEvent()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
