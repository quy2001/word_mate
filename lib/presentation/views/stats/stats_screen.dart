import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_state.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';
import 'bloc/stats_bloc.dart';
import 'bloc/stats_event.dart';
import 'bloc/stats_state.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => injector<StatsBloc>()..add(LoadStatsEvent()),
      // Thêm từ bằng nút "+" ngay tại tab này thì số liệu cũng phải đổi theo
      child: BlocListener<HomeBloc, HomeState>(
        listenWhen: (prev, curr) => curr.status == HomeStatus.loaded && prev != curr,
        listener: (context, _) => context.read<StatsBloc>().add(LoadStatsEvent()),
        child: const _StatsView(),
      ),
    );
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.wide)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          Text(
            l10n.navStats,
            style: TextStyle(
              color: context.palette.ink,
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          BlocBuilder<StatsBloc, StatsState>(
            builder: (context, state) {
              if (state.status == StatsStatus.error) {
                return LoadErrorView(
                  message: l10n.failedToLoadData,
                  onRetry: () => context.read<StatsBloc>().add(LoadStatsEvent()),
                );
              }
              if (state.status != StatsStatus.loaded) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(color: context.palette.accent),
                  ),
                );
              }

              return Entrance(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OverviewGrid(
                    cards: [
                      _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: const Color(0xFFFF9F43),
                        title: l10n.dayStreak,
                        value: state.dayStreak,
                        subtitle: l10n.daysInARow,
                      ),
                      _StatCard(
                        icon: Icons.style_rounded,
                        iconColor: context.palette.accent,
                        title: l10n.wordsSaved,
                        value: state.totalWords,
                        subtitle: l10n.totalVocabulary,
                      ),
                      _StatCard(
                        icon: Icons.check_circle_rounded,
                        iconColor: context.palette.positive,
                        title: l10n.mastered,
                        value: state.masteredWords,
                        subtitle: l10n.retentionSolid,
                      ),
                      _StatCard(
                        icon: Icons.auto_stories_rounded,
                        iconColor: const Color(0xFF54A0FF),
                        title: l10n.learning,
                        value: state.learningWords,
                        subtitle: l10n.inProgress,
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Weekly Activity Bar Chart
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: context.palette.card(0.06),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: context.palette.line(0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                              l10n.weeklyActivity,
                              style: TextStyle(
                                color: context.palette.ink,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            ),
                            SizedBox(width: 8.w),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: context.palette.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                l10n.reviewsCount(state.totalReviews),
                                style: TextStyle(
                                  color: context.palette.accentInk,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),
                        _buildWeeklyBarChart(context, state.weeklyActivity),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Accuracy & Due Summary
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.palette.accentDeep.withValues(alpha: 0.3),
                          context.palette.accent.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: context.palette.accent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Flexible(
                          child: _SummaryItem(
                          label: l10n.accuracy,
                          value: state.accuracy,
                          format: (v) => '${NumberFormat('0.0', l10n.localeName).format(v)}%',
                          icon: Icons.track_changes_rounded,
                          color: context.palette.positive,
                        )),
                        Container(
                          width: 1,
                          height: 40.h,
                          color: context.palette.ink.withValues(alpha: 0.15),
                        ),
                        Flexible(
                          child: _SummaryItem(
                          label: l10n.dueToday,
                          value: state.dueWords,
                          format: (v) => '${v.round()}',
                          icon: Icons.alarm_rounded,
                          color: context.palette.badge,
                        )),
                      ],
                    ),
                  ),
                  SizedBox(height: 120.h),
                ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBarChart(BuildContext context, List<Map<String, dynamic>> activity) {
    if (activity.isEmpty) return const SizedBox.shrink();

    final locale = Localizations.localeOf(context).languageCode;
    int maxCount = 1;
    for (final item in activity) {
      final c = (item['count'] as int?) ?? 0;
      if (c > maxCount) maxCount = c;
    }

    return SizedBox(
      height: 130.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: activity.indexed.map((entry) {
          final (i, item) = entry;
          final count = (item['count'] as int?) ?? 0;
          final date = item['day'] as DateTime;
          final dayLabel = DateFormat('E', locale).format(date);

          // Chữ to thì cột thấp lại, không tràn khung
          return Expanded(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                '$count',
                style: TextStyle(
                  color: count > 0 ? context.palette.ink : context.palette.ink.withValues(alpha: 0.65),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
                ),
              ),
              SizedBox(height: 6.h),
              Flexible(
                child: LayoutBuilder(
                builder: (_, box) => GrowTo(
                count / maxCount,
                delay: 80 * i,
                builder: (context, part) => Container(
                width: 22.w,
                height: max(6.h, min(80.h, box.maxHeight) * part),
                decoration: BoxDecoration(
                  gradient: count > 0
                      ? LinearGradient(
                          colors: [context.palette.accent, context.palette.accentDeep],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                      : null,
                  color: count > 0 ? null : context.palette.fill(0.08),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                ),
                ),
                ),
              ),
              SizedBox(height: 8.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  dayLabel,
                  style: TextStyle(
                    color: context.palette.ink.withValues(alpha: 0.65),
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Hai ô mỗi hàng, màn đủ rộng thì bốn ô.
class _OverviewGrid extends StatelessWidget {
  final List<Widget> cards;

  const _OverviewGrid({required this.cards});

  @override
  Widget build(BuildContext context) {
    final perRow = context.columns(ContentWidth.wide, minWidth: 145, gap: 14) >= 4 ? 4 : 2;
    return Column(
      children: [
        for (var first = 0; first < cards.length; first += perRow) ...[
          if (first > 0) SizedBox(height: 14.h),
          Row(
            children: [
              for (final (i, card) in cards.skip(first).take(perRow).indexed) ...[
                if (i > 0) SizedBox(width: 14.w),
                Expanded(child: card),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final int value;
  final String subtitle;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.06),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              CountText.whole(
                value,
                style: TextStyle(
                  color: context.palette.ink,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            style: TextStyle(
              color: context.palette.ink,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            subtitle,
            style: TextStyle(
              color: context.palette.ink.withValues(alpha: 0.65),
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final num value;
  final String Function(num value) format;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.format,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28.sp),
        SizedBox(width: 12.w),
        Flexible(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CountText(
              value,
              format: format,
              style: TextStyle(
                color: context.palette.ink,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: context.palette.ink.withValues(alpha: 0.65),
                fontSize: 12.sp,
              ),
            ),
          ],
          ),
        ),
      ],
    );
  }
}
