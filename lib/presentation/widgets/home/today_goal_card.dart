import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';

class TodayGoalCard extends StatelessWidget {
  /// Số từ mới đã học hôm nay.
  final int todayLearned;
  final int dailyGoal;

  /// Số từ mới còn có thể học hôm nay; ít hơn phần còn thiếu thì phải thêm từ.
  final int newWordsToday;

  const TodayGoalCard({
    super.key,
    required this.todayLearned,
    required this.dailyGoal,
    required this.newWordsToday,
  });

  String _getMessage(AppLocalizations l10n) {
    final remaining = dailyGoal - todayLearned;
    if (remaining <= 0) return l10n.goalCrushed;
    if (newWordsToday == 0) return l10n.goalNeedsWords(remaining);
    if (todayLearned == 0) return l10n.goalNotStarted(remaining);
    // Chỉ báo "sắp xong" khi đã đạt ít nhất 80% mục tiêu
    if (todayLearned >= dailyGoal * 0.8) return l10n.almostThere(remaining);
    return l10n.goalInProgress(remaining);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.12),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80.w,
            height: 80.w,
            child: GrowTo(
              dailyGoal > 0 ? (todayLearned / dailyGoal).clamp(0.0, 1.0) : 0.0,
              builder: (context, progress) => CustomPaint(
                painter: GoalRingPainter(
                  track: context.palette.ink.withValues(alpha: 0.1),
                  colors: context.palette.goalColors,
                  progress: progress,
                ),
              // Máy đặt chữ to thì thu lại cho lọt trong vòng
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountText.whole(
                      todayLearned,
                      style: TextStyle(
                        color: context.palette.ink,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '/$dailyGoal',
                      style: TextStyle(
                        color: context.palette.ink.withValues(alpha: 0.65),
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
                ),
              ),
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.todaysGoal,
                  style: TextStyle(
                    color: context.palette.ink,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  l10n.learnedToday(todayLearned, dailyGoal),
                  style: TextStyle(
                    color: context.palette.goalColors.first,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  _getMessage(l10n),
                  style: TextStyle(
                    color: context.palette.ink.withValues(alpha: 0.7),
                    fontSize: 13.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GoalRingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final List<Color> colors;
  final double strokeWidth;

  const GoalRingPainter({
    required this.progress,
    required this.track,
    required this.colors,
    this.strokeWidth = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - strokeWidth * 0.75;

    // Background ring
    final bgPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;
    final circle = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * pi * progress;
    final arc = Paint()
      ..shader = SweepGradient(
        colors: [colors.last, colors.first],
        endAngle: max(sweep, 0.01),
        // Xoay lùi một chút để đầu nét tròn không lẫn màu cuối dải
        transform: const GradientRotation(-pi / 2 - 0.12),
      ).createShader(circle)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(circle, -pi / 2, sweep, false, arc);

    // Quầng sáng ở đầu nét
    final angle = -pi / 2 + sweep;
    final tip = center + Offset(cos(angle), sin(angle)) * radius;
    final glow = strokeWidth * 1.7;
    canvas
      ..drawCircle(
        tip,
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: [colors.first.withValues(alpha: 0.55), colors.first.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: tip, radius: glow)),
      )
      ..drawCircle(tip, strokeWidth * 0.24, Paint()..color = Colors.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant GoalRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors || oldDelegate.track != track;
}
