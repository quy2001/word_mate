import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Vầng trăng chạy theo mục tiêu hôm nay, bên dưới là số lượt ôn 7 ngày.
/// Luôn là bầu trời đêm nên dùng màu riêng, không theo giao diện.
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
    const soft = Color(0xFFD5D2F5);

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF171A42), Color(0xFF2A2763), Color(0xFF54407F)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: CustomPaint(
        painter: const _StarsPainter(),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      l10n.widgetProgress,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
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
                  builder: (_, value, child) => CustomPaint(painter: _MoonArcPainter(value), child: child),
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
                              color: Colors.white,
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
                            Text('${d.count}', style: TextStyle(color: soft, fontSize: 11.sp)),
                            SizedBox(height: 4.h),
                            Container(
                              width: 24.w,
                              height: 54.h,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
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
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFF7D9A0), Color(0xFFB596F0)],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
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
                                color: i == week.length - 1 ? Colors.white : soft,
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
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(5);
    for (var i = 0; i < 34; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height * 0.7),
        0.6 + random.nextDouble(),
        Paint()..color = Colors.white.withValues(alpha: 0.25 + random.nextDouble() * 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter oldDelegate) => false;
}

class _MoonArcPainter extends CustomPainter {
  final double progress;

  const _MoonArcPainter(this.progress);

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
      ..drawArc(arc, pi, pi, false, line..color = Colors.white.withValues(alpha: 0.16))
      ..drawArc(
        arc,
        pi,
        pi * progress,
        false,
        line
          ..color = Colors.white
          ..shader = const LinearGradient(colors: [Color(0xFFA585F0), Color(0xFFF7D9A0)]).createShader(arc),
      );
    final angle = pi * (1 + progress);
    final moon = center + Offset(cos(angle), sin(angle)) * radius;
    final spot = Paint()..color = const Color(0xFFD3CFE4);
    canvas
      ..drawCircle(moon, 22, Paint()..color = Colors.white.withValues(alpha: 0.14))
      ..drawCircle(moon, 14, Paint()..color = const Color(0xFFF5F2FF))
      ..drawCircle(moon + const Offset(-4, -3), 3, spot)
      ..drawCircle(moon + const Offset(4, 4), 4, spot);
  }

  @override
  bool shouldRepaint(_MoonArcPainter oldDelegate) => oldDelegate.progress != progress;
}
