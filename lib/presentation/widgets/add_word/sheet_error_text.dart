import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

/// Thông báo lỗi nằm trong bottom sheet (SnackBar sẽ bị sheet che mất).
class SheetErrorText extends StatelessWidget {
  final String message;

  const SheetErrorText(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: context.palette.dangerText, size: 18.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: context.palette.dangerText, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
