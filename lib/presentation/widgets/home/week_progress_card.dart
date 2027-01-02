import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';

/// Mặt trời (giao diện tối là mặt trăng) chạy theo mục tiêu hôm nay, bên dưới
/// là số lượt ôn 7 ngày.
class WeekProgressCard extends StatelessWidget {
  final int learnedToday;
  final int dailyGoal;
  final List<({DateTime day, int count})> week;

  const WeekProgressCard({
    super.key,
    required this.learnedToday,
    required this.dailyGoal,
    required this.week,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final left = dailyGoal - learnedToday;
    final most = week.fold(1, (m, d) => max(m, d.count));
    final palette = context.palette;
    final soft = palette.ink.withValues(alpha: 0.7);

    return HomeCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  l10n.widgetProgress,
                  style: HomeCard.titleStyle(context),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                left > 0 ? l10n.goalLeft(left) : l10n.goalReached,
                style: TextStyle(color: soft, fontSize: 13.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: 220.w,
            height: 126.w,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: context.reduceMotion ? null : 0, end: dailyGoal > 0 ? (learnedToday / dailyGoal).clamp(0.0, 1.0) : 0.0),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeInOutCubic,
              builder: (_, value, child) => CustomPaint(painter: _DayArcPainter(value, palette), child: child),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CountText.whole(
                        learnedToday,
                        suffix: '/$dailyGoal',
                        style: TextStyle(
                          color: palette.ink,
                          fontSize: 34.sp,
                          height: 1.1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(l10n.newWordsTodayLabel, style: TextStyle(color: soft, fontSize: 13.sp)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              for (final (i, d) in week.indexed)
                Expanded(
                  child: Semantics(
                    label: '${DateFormat.EEEE(locale).format(d.day)}: ${l10n.reviewsCount(d.count)}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text('${d.count}', style: TextStyle(color: soft, fontSize: 12.sp)),
                        SizedBox(height: 4.h),
                        Container(
                          width: 24.w,
                          height: 54.h,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: palette.fill(0.1),
                            borderRadius: BorderRadius.circular(12.w),
                          ),
                          child: d.count == 0
                              ? null
                              : GrowTo(
                                  d.count / most,
                                  delay: 90 * i,
                                  builder: (_, part) => Container(
                                  width: 24.w,
                                  height: max(24.w, 54.h * part),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.w),
                                    // Hôm nay đậm, các ngày trước nhạt hơn
                                    color: palette.accentInk.withValues(alpha: i == week.length - 1 ? 1 : 0.5),
                                  ),
                                ),
                                ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          locale == 'vi'
                              ? (d.day.weekday == DateTime.sunday ? 'CN' : 'T${d.day.weekday + 1}')
                              : DateFormat.E(locale).format(d.day),
                          style: TextStyle(
                            color: i == week.length - 1 ? palette.ink : soft,
                            fontSize: 12.sp,
                            fontWeight: i == week.length - 1 ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayArcPainter extends CustomPainter {
  final double progress;
  final AppPalette palette;

  const _DayArcPainter(this.progress, this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2 - 16;
    final center = Offset(size.width / 2, size.height - 4);
    final arc = Rect.fromCircle(center: center, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(arc, pi, pi, false, line..color = palette.fill(0.14))
      ..drawArc(arc, pi, pi * progress, false, line..color = palette.accentInk);

    final angle = pi * (1 + progress);
    final at = center + Offset(cos(angle), sin(angle)) * radius;
    if (palette.isDark) {
      final spot = Paint()..color = const Color(0xFFD3CFE4);
      canvas
        ..drawCircle(at, 20, Paint()..color = palette.ink.withValues(alpha: 0.14))
        ..drawCircle(at, 13, Paint()..color = const Color(0xFFF5F2FF))
        ..drawCircle(at + const Offset(-4, -3), 3, spot)
        ..drawCircle(at + const Offset(4, 4), 3.6, spot);
      return;
    }
    final ray = Paint()
      ..color = palette.navMark
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    // Viền màu thẻ tách mặt trời khỏi vòng cung
    canvas.drawCircle(at, 19, Paint()..color = palette.card(1));
    for (var i = 0; i < 8; i++) {
      final way = Offset(cos(pi * i / 4), sin(pi * i / 4));
      canvas.drawLine(at + way * 13, at + way * 16, ray);
    }
    canvas.drawCircle(at, 9.5, ray);
  }

  @override
  bool shouldRepaint(_DayArcPainter old) => old.progress != progress || old.palette != palette;
}
