import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';

/// Nút đóng, thanh tiến độ và số thứ tự ở đầu mọi phiên học.
class SessionHeader extends StatelessWidget {
  final int done;
  final int total;

  const SessionHeader({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.sidePadding(16.w, ContentWidth.card), vertical: 8.h),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.close_rounded,
            tooltip: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
          if (total > 0) ...[
            SizedBox(width: 12.w),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: done / total),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, __) => LinearProgressIndicator(
                    value: value,
                    minHeight: 8.h,
                    color: context.palette.accent,
                    backgroundColor: context.palette.fill(0.12),
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              '${min(done + 1, total)}/$total',
              style: TextStyle(color: context.palette.ink, fontSize: 15.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ],
      ),
    );
  }
}

class SessionResult extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final List<Widget> actions;

  /// Nội dung nằm giữa lời nhắn và các nút.
  final Widget? details;

  /// Học xong một lượt: vẽ dấu hoàn thành thay cho biểu tượng.
  final bool isDone;

  const SessionResult({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.message,
    required this.actions,
    this.isDone = false,
    this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: context.sidePadding(32.w, ContentWidth.form), vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDone) SuccessMark(size: 112.sp, color: iconColor) else Icon(icon, color: iconColor, size: 88.sp),
            SizedBox(height: 20.h),
            Text(
              title,
              style: TextStyle(color: context.palette.ink, fontSize: 24.sp, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              SizedBox(height: 8.h),
              Text(
                message!,
                style: TextStyle(color: context.palette.ink.withValues(alpha: 0.75), fontSize: 16.sp),
                textAlign: TextAlign.center,
              ),
            ],
            if (details != null) ...[SizedBox(height: 20.h), details!],
            SizedBox(height: 32.h),
            for (final (i, action) in actions.indexed) ...[
              Entrance(index: i + 2, child: action),
              SizedBox(height: 12.h),
            ],
          ],
        ),
      ),
    );
  }
}

class SessionPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SessionPrimaryButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: context.palette.accentStrong,
        foregroundColor: context.palette.onAccent,
        disabledBackgroundColor: context.palette.fill(0.1),
        disabledForegroundColor: context.palette.ink.withValues(alpha: 0.6),
        minimumSize: Size(double.infinity, 50.h),
      ),
      child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
    );
  }
}

class SessionSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const SessionSecondaryButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: context.palette.ink,
        side: BorderSide(color: context.palette.line(0.3)),
        minimumSize: Size(double.infinity, 50.h),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
      ),
    );
  }
}
