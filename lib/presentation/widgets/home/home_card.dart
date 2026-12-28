import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

/// Khung thẻ và kiểu tiêu đề dùng chung cho widget trang chủ.
class HomeCard extends StatelessWidget {
  final Widget child;

  const HomeCard({super.key, required this.child});

  static TextStyle titleStyle(BuildContext context) => TextStyle(
        color: context.palette.ink,
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
      );

  static TextStyle noteStyle(BuildContext context) =>
      TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 13.sp);

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: context.palette.card(0.08),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: context.palette.line(0.12)),
        ),
        child: child,
      );
}
