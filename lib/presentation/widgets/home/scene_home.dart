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
          SizedBox(width: 8.w),
          const _StyleMenu(),
        ],
      ),
    );
  }
}

/// Nút đổi giao diện: hiện tên cảnh đang dùng, chạm vào thì thả xuống bốn cảnh và
/// lối vào màn tuỳ chỉnh.
class _StyleMenu extends StatelessWidget {
  static const _scenes = [AppStyle.terrace, AppStyle.bay, AppStyle.oldTown, AppStyle.riverNight];
  static const _closing = Duration(milliseconds: 120);

  const _StyleMenu();

  Future<void> _onSelected(BuildContext context, AppStyle style) async {
    final cubit = context.read<AppearanceCubit>();
    // Mục cuối danh sách dùng giá trị classic để mở màn tuỳ chỉnh
    if (style == AppStyle.classic) return AppearanceScreen.open(context);
    if (style == cubit.state.style) return;
    if (cubit.state.followsClock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.followClockOff)),
      );
    }
    // Chờ danh sách khép hẳn để không lọt vào hiệu ứng đổi cảnh
    await Future<void>.delayed(_closing + const Duration(milliseconds: 40));
    if (context.mounted) StyleReveal.run(context, () => cubit.selectStyle(style));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final label = TextStyle(color: palette.ink, fontSize: 13.sp, fontWeight: FontWeight.w600);
    return PopupMenuButton<AppStyle>(
      tooltip: l10n.changeStyle,
      position: PopupMenuPosition.under,
      offset: Offset(0, 8.h),
      popUpAnimationStyle: const AnimationStyle(reverseDuration: _closing),
      color: palette.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      clipBehavior: Clip.antiAlias,
      menuPadding: EdgeInsets.all(6.w),
      constraints: BoxConstraints(minWidth: 220.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: palette.line(0.12)),
      ),
      borderRadius: BorderRadius.circular(26.r),
      onSelected: (style) => _onSelected(context, style),
      itemBuilder: (_) => [
        for (final style in _scenes)
          PopupMenuItem(
            value: style,
            height: 48,
            padding: EdgeInsets.zero,
            child: _StyleOption(
              icon: style.icon,
              name: style.label(l10n),
              isSelected: style == palette.style,
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: AppStyle.classic,
          height: 48,
          padding: EdgeInsets.zero,
          child: _StyleOption(icon: Icons.tune_rounded, name: l10n.appearance),
        ),
      ],
      child: Semantics(
        button: true,
        hint: l10n.changeStyle,
        child: Container(
        constraints: BoxConstraints(minHeight: max(48, 44.w), maxWidth: 190.w),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(color: palette.fill(0.1), borderRadius: BorderRadius.circular(26.r)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.palette_outlined, color: palette.ink, size: 20.sp),
            SizedBox(width: 8.w),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(palette.style.label(l10n), maxLines: 1, style: label),
              ),
            ),
            SizedBox(width: 2.w),
            Icon(Icons.expand_more_rounded, color: palette.ink, size: 20.sp),
          ],
        ),
      ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final IconData icon;
  final String name;
  final bool isSelected;

  const _StyleOption({required this.icon, required this.name, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: isSelected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? palette.accent.withValues(alpha: 0.16) : null,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: palette.ink, size: 22.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 15.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, size: 20.sp, color: palette.accentInk),
          ],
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
