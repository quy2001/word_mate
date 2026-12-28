import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/style_reveal.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';
import 'package:word_mate/presentation/theme/style_labels.dart';
import 'package:word_mate/presentation/views/appearance/appearance_screen.dart';
import 'package:word_mate/presentation/views/home/bloc/home_state.dart';
import 'package:word_mate/presentation/widgets/home/home_widget_list.dart';
import 'package:word_mate/presentation/widgets/home/today_goal_card.dart';

/// Trang chủ của các giao diện có cảnh: cảnh tràn lên tận mép trên, thanh tiến
/// độ kèm nút đổi buổi, rồi tới các widget. Cuộn xuống thì hiện thanh thu gọn.
class SceneHome extends StatefulWidget {
  final HomeState state;
  final HomeActions actions;

  const SceneHome({super.key, required this.state, required this.actions});

  @override
  State<SceneHome> createState() => _SceneHomeState();
}

class _SceneHomeState extends State<SceneHome> {
  final _scroll = ScrollController();
  final _isPastScene = ValueNotifier(false);
  final _scrolled = ValueNotifier(0.0);

  /// Điện thoại: cảnh là dải trên cùng. Tablet dọc: dải cao hơn để không cắt mất
  /// trời. Màn ngang: cảnh là một thẻ ở đầu cột trái.
  double get _sceneHeight {
    final screen = MediaQuery.sizeOf(context);
    if (_isCard) return min(screen.width * 0.36, screen.height * 0.62);
    if (context.isTabletWidth) return min(screen.width * 0.64, screen.height * 0.46);
    return 268.h + MediaQuery.paddingOf(context).top;
  }

  bool get _isCard => context.isLandscape && HomeWidgetList.hasTwoColumns(context);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      _isPastScene.value = _scroll.offset > _sceneHeight - 70.h;
      if (!_isPastScene.value) _scrolled.value = _scroll.offset;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _isPastScene.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  /// Cảnh kèm lời chào và thanh tiến độ gối lên mép dưới.
  Widget _buildScene({required bool isCard}) {
    final state = widget.state;
    final height = _sceneHeight;
    final round = Radius.circular(36.r);
    final side = isCard ? 16.w : context.sidePadding(16.w, ContentWidth.card);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: isCard ? BorderRadius.all(round) : BorderRadius.vertical(bottom: round),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: ValueListenableBuilder(
              valueListenable: _isPastScene,
              builder: (_, isPast, __) => SceneView(
                style: context.palette.style,
                learned: state.todayLearnedCount,
                goal: state.dailyGoal,
                animate: !isPast,
                scroll: _scrolled,
                cropTop: context.isTabletWidth ? 0.6 : 1,
              ),
            ),
          ),
        ),
        Positioned(
          top: isCard ? 16.h : MediaQuery.paddingOf(context).top + 6.h,
          left: 16.w,
          right: 16.w,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Entrance(index: 1, child: _GreetingPill(state: state)),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(side, height - 36.h, side, 0),
          child: Entrance(index: 2, child: _ProgressBar(state: state)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isCard = _isCard;
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _scroll,
          // Không kéo giãn được ở mép trên để cảnh không bị hở nền
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.only(
            top: isCard ? MediaQuery.paddingOf(context).top + 16.h : 0,
            bottom: 120.h,
          ),
          child: Column(
            children: [
              if (!isCard) ...[_buildScene(isCard: false), SizedBox(height: 18.h)],
              HomeWidgetList(
                state: state,
                actions: widget.actions,
                lead: isCard ? _buildScene(isCard: true) : null,
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder(
            valueListenable: _isPastScene,
            builder: (_, isPast, child) => IgnorePointer(
              ignoring: !isPast,
              child: ExcludeSemantics(
                excluding: !isPast,
                child: AnimatedOpacity(
                  opacity: isPast ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: child,
                ),
              ),
            ),
            child: _CompactBar(state: state),
          ),
        ),
      ],
    );
  }
}

String _todayText(BuildContext context) =>
    DateFormat('EEEE, dd MMM', Localizations.localeOf(context).languageCode).format(DateTime.now());

class _GreetingPill extends StatelessWidget {
  final HomeState state;

  const _GreetingPill({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? l10n.goodMorning : (hour < 17 ? l10n.goodAfternoon : l10n.goodEvening);
    return Container(
      padding: EdgeInsets.fromLTRB(6.w, 6.w, 16.w, 6.w),
      decoration: BoxDecoration(
        color: palette.card(1).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(shape: BoxShape.circle, color: palette.fill(0.1)),
            child: ClipOval(
              child: state.avatarPath != null
                  ? Image.asset(state.avatarPath!, fit: BoxFit.cover)
                  : Icon(Icons.person, color: palette.ink, size: 22.sp),
            ),
          ),
          SizedBox(width: 10.w),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting, ${state.nickname.isEmpty ? l10n.defaultNickname : state.nickname}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: palette.ink, fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
                Text(
                  _todayText(context),
                  style: TextStyle(color: palette.ink.withValues(alpha: 0.75), fontSize: 12.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRing extends StatelessWidget {
  final HomeState state;
  final double size;
  final double strokeWidth;
  final Widget? child;

  const _GoalRing({required this.state, required this.size, required this.strokeWidth, this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: GrowTo(
        state.dailyGoal > 0 ? (state.todayLearnedCount / state.dailyGoal).clamp(0.0, 1.0) : 0,
        builder: (context, progress) => CustomPaint(
        painter: GoalRingPainter(
          progress: progress,
          track: palette.line(0.12),
          colors: palette.isDark ? [palette.accentSoft, palette.accentSoft] : palette.goalColors,
          strokeWidth: strokeWidth,
        ),
        child: child == null ? null : Center(child: child),
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final HomeState state;

  const _ProgressBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 8.h, 8.w, 8.h),
      decoration: BoxDecoration(
        color: palette.card(1),
        borderRadius: BorderRadius.circular(38.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          _GoalRing(
            state: state,
            size: 44.w,
            strokeWidth: 3.5,
            child: Icon(palette.style.icon, color: palette.accentInk, size: 20.sp),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CountText.whole(
                    state.todayLearnedCount,
                    suffix: '/${state.dailyGoal}',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 20.sp,
                      height: 1.15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(l10n.wordsLearnedLabel, style: TextStyle(color: palette.ink, fontSize: 12.sp)),
                ],
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Container(
            decoration: BoxDecoration(color: palette.fill(0.1), borderRadius: BorderRadius.circular(24.r)),
            child: Row(
              children: [
                for (final (style, icon) in const [
                  (AppStyle.garden, Icons.wb_twilight_rounded),
                  (AppStyle.pond, Icons.wb_sunny_outlined),
                  (AppStyle.paper, Icons.menu_book_rounded),
                  (AppStyle.night, Icons.nightlight_outlined),
                ])
                  _StyleButton(style: style, icon: icon),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          IconButton(
            style: IconButton.styleFrom(backgroundColor: palette.fill(0.1), fixedSize: Size.square(42.w)),
            icon: Icon(Icons.palette_outlined, color: palette.ink, size: 20.sp),
            tooltip: l10n.appearance,
            onPressed: () => AppearanceScreen.open(context),
          ),
        ],
      ),
    );
  }
}

class _StyleButton extends StatelessWidget {
  final AppStyle style;
  final IconData icon;

  const _StyleButton({required this.style, required this.icon});

  void _select(BuildContext context) {
    final cubit = context.read<AppearanceCubit>();
    if (style == cubit.state.style) return;
    if (cubit.state.followsClock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.followClockOff)),
      );
    }
    StyleReveal.run(context, () => cubit.selectStyle(style));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isSelected = style == palette.style;
    return Tooltip(
      message: '${style.dayPart(l10n)}: ${style.label(l10n)}',
      child: Semantics(
        selected: isSelected,
        button: true,
        child: GestureDetector(
          onTap: () => _select(context),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4.w, horizontal: 1.5.w),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutBack,
              width: 35.w,
              height: 38.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? palette.accentStrong : Colors.transparent,
              ),
              child: Icon(icon, color: isSelected ? palette.onAccent : palette.ink, size: 19.sp),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactBar extends StatelessWidget {
  final HomeState state;

  const _CompactBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.sidePadding(20.w, ContentWidth.grid),
        MediaQuery.paddingOf(context).top + 8.h,
        context.sidePadding(20.w, ContentWidth.grid),
        10.h,
      ),
      decoration: BoxDecoration(
        color: palette.background.first,
        border: Border(bottom: BorderSide(color: palette.line(0.12))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.today,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24.sp,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _todayText(context),
                  style: TextStyle(color: palette.ink.withValues(alpha: 0.75), fontSize: 13.sp),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(8.w, 6.h, 14.w, 6.h),
            decoration: BoxDecoration(color: palette.card(1), borderRadius: BorderRadius.circular(26.r)),
            child: Row(
              children: [
                _GoalRing(state: state, size: 28.w, strokeWidth: 3.5),
                SizedBox(width: 8.w),
                Text(
                  l10n.learnedPill(state.todayLearnedCount, state.dailyGoal),
                  style: TextStyle(color: palette.ink, fontSize: 13.5.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
