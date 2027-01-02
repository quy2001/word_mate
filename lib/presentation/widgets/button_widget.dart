import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

class ButtonWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final Widget? iconBefore;
  final Widget? iconAfter;

  final bool isOutline;
  final Color? primaryColor;

  const ButtonWidget._({
    super.key,
    required this.title,
    this.onPressed,
    this.iconBefore,
    this.iconAfter,
    this.isOutline = false,
    this.primaryColor,
  });

  factory ButtonWidget.primary({
    Key? key,
    required String title,
    VoidCallback? onPressed,
    Widget? iconBefore,
    Widget? iconAfter,
  }) {
    return ButtonWidget._(
      key: key,
      title: title,
      onPressed: onPressed,
      iconBefore: iconBefore,
      iconAfter: iconAfter,
      isOutline: false,
    );
  }

  factory ButtonWidget.outline({
    Key? key,
    required String title,
    VoidCallback? onPressed,
    Widget? iconBefore,
    Widget? iconAfter,
    Color? color,
  }) {
    return ButtonWidget._(
      key: key,
      title: title,
      onPressed: onPressed,
      iconBefore: iconBefore,
      iconAfter: iconAfter,
      isOutline: true,
      primaryColor: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = this.primaryColor ?? context.palette.accent;
    final bool isEnabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: isEnabled,
      child: GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(isOutline ? 16.r : 30.r),
          color: isEnabled
              ? (isOutline ? primaryColor.withValues(alpha: 0.15) : context.palette.ink.withValues(alpha: 0.15))
              : context.palette.fill(0.05),
          border: Border.all(
            color: isEnabled
                ? (isOutline ? primaryColor.withValues(alpha: 0.8) : primaryColor.withValues(alpha: 0.8))
                : context.palette.line(0.1),
            width: 1.5.w,
          ),
          boxShadow: (isEnabled && !isOutline)
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    spreadRadius: 1,
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconBefore != null) ...[
              iconBefore!,
              SizedBox(width: 8.w),
            ],
            Text(
              title,
              style: TextStyle(
                color: isEnabled
                    ? context.palette.ink
                    : context.palette.ink.withValues(alpha: 0.5),
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (iconAfter != null) ...[
              SizedBox(width: 8.w),
              iconAfter!,
            ],
          ],
        ),
      ),
      ),
    );
  }
}
